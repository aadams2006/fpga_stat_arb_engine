module fpga_stat_arb_top #(
    parameter logic [15:0] SYMBOL_A = 16'd1,
    parameter logic [15:0] SYMBOL_B = 16'd2,
    parameter logic [31:0] BETA_Q16 = 32'd65536,
    parameter integer WINDOW_SIZE = 16,
    parameter integer Z_FRAC_BITS = 8,
    parameter integer ENTRY_Z_X100 = 200
) (
    input  logic                    clk,
    input  logic                    rst_n,
    input  logic                    s_valid,
    output logic                    s_ready,
    input  logic [127:0]            s_data,

    output logic                    signal_valid,
    output logic [1:0]              signal,
    output logic signed [31:0]      spread_out,
    output logic signed [31:0]      mean_out,
    output logic [31:0]             variance_out,
    output logic [31:0]             stddev_out,
    output logic signed [31:0]      zscore_q_out,
    output logic [31:0]             latency_cycles,
    output logic [$clog2(WINDOW_SIZE+1)-1:0] sample_count
);
  import market_msg_pkg::*;

  logic [7:0]  msg_type;
  logic [15:0] symbol_id;
  logic [31:0] price_ticks;
  logic [31:0] quantity;

  logic accepted;
  logic recognized_type;
  logic relevant_event;

  logic [31:0] bid_a, ask_a, bid_qty_a, ask_qty_a;
  logic [31:0] bid_b, ask_b, bid_qty_b, ask_qty_b;
  logic bid_valid_a, ask_valid_a, bid_valid_b, ask_valid_b;
  logic event_a, event_b;

  logic [31:0] mid_a, mid_b;
  logic signed [31:0] current_spread;

  logic sample_pending;
  logic [31:0] sample_origin_cycle;
  logic sample_valid;
  logic stats_valid;
  logic [31:0] stats_origin_cycle;
  logic [31:0] cycle_counter;

  assign msg_type    = s_data[127:120];
  assign symbol_id   = s_data[119:104];
  assign price_ticks = s_data[103:72];
  assign quantity    = s_data[71:40];

  assign s_ready = 1'b1;
  assign accepted = s_valid && s_ready;
  assign recognized_type = (msg_type >= MSG_BID_UPDATE) && (msg_type <= MSG_ASK_EXEC);
  assign relevant_event = accepted && recognized_type &&
                          ((symbol_id == SYMBOL_A) || (symbol_id == SYMBOL_B));
  assign event_a = accepted && recognized_type && (symbol_id == SYMBOL_A);
  assign event_b = accepted && recognized_type && (symbol_id == SYMBOL_B);

  top_of_book book_a (
      .clk(clk), .rst_n(rst_n), .event_valid(event_a),
      .msg_type(msg_type), .price_ticks(price_ticks), .quantity(quantity),
      .bid_price(bid_a), .ask_price(ask_a), .bid_qty(bid_qty_a), .ask_qty(ask_qty_a),
      .bid_valid(bid_valid_a), .ask_valid(ask_valid_a)
  );

  top_of_book book_b (
      .clk(clk), .rst_n(rst_n), .event_valid(event_b),
      .msg_type(msg_type), .price_ticks(price_ticks), .quantity(quantity),
      .bid_price(bid_b), .ask_price(ask_b), .bid_qty(bid_qty_b), .ask_qty(ask_qty_b),
      .bid_valid(bid_valid_b), .ask_valid(ask_valid_b)
  );

  pair_spread #(.BETA_Q16(BETA_Q16)) spread_calc (
      .bid_a(bid_a), .ask_a(ask_a), .bid_b(bid_b), .ask_b(ask_b),
      .mid_a(mid_a), .mid_b(mid_b), .spread(current_spread)
  );

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      cycle_counter       <= 32'd0;
      sample_pending      <= 1'b0;
      sample_origin_cycle <= 32'd0;
    end else begin
      cycle_counter  <= cycle_counter + 32'd1;
      sample_pending <= relevant_event;
      if (relevant_event)
        sample_origin_cycle <= cycle_counter;
    end
  end

  assign sample_valid = sample_pending && bid_valid_a && ask_valid_a && bid_valid_b && ask_valid_b;
  assign spread_out = current_spread;

  rolling_stats #(
      .WINDOW_SIZE(WINDOW_SIZE),
      .Z_FRAC_BITS(Z_FRAC_BITS)
  ) stats (
      .clk(clk), .rst_n(rst_n),
      .sample_valid(sample_valid),
      .sample_in(current_spread),
      .origin_cycle_in(sample_origin_cycle),
      .stats_valid(stats_valid),
      .mean_out(mean_out),
      .variance_out(variance_out),
      .stddev_out(stddev_out),
      .zscore_q_out(zscore_q_out),
      .origin_cycle_out(stats_origin_cycle),
      .sample_count(sample_count)
  );

  signal_engine #(
      .Z_FRAC_BITS(Z_FRAC_BITS),
      .ENTRY_Z_X100(ENTRY_Z_X100)
  ) decision (
      .stats_valid(stats_valid),
      .zscore_q(zscore_q_out),
      .signal_valid(signal_valid),
      .signal(signal)
  );

  assign latency_cycles = cycle_counter - stats_origin_cycle;
endmodule
