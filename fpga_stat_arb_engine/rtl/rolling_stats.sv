module rolling_stats #(
    parameter integer WINDOW_SIZE = 16,
    parameter integer Z_FRAC_BITS = 8
) (
    input  logic                     clk,
    input  logic                     rst_n,
    input  logic                     sample_valid,
    input  logic signed [31:0]        sample_in,
    input  logic [31:0]               origin_cycle_in,
    output logic                     stats_valid,
    output logic signed [31:0]        mean_out,
    output logic [31:0]               variance_out,
    output logic [31:0]               stddev_out,
    output logic signed [31:0]        zscore_q_out,
    output logic [31:0]               origin_cycle_out,
    output logic [$clog2(WINDOW_SIZE+1)-1:0] sample_count
);
  localparam integer PTR_WIDTH = (WINDOW_SIZE <= 2) ? 1 : $clog2(WINDOW_SIZE);
  localparam integer CNT_WIDTH = $clog2(WINDOW_SIZE + 1);

  logic signed [31:0] samples [0:WINDOW_SIZE-1];
  logic [PTR_WIDTH-1:0] write_ptr;
  logic [CNT_WIDTH-1:0] count;
  logic signed [63:0] sum;
  logic [63:0] sum_sq;

  logic signed [31:0] old_sample;
  logic signed [63:0] sum_next;
  logic signed [63:0] sample_ext;
  logic signed [63:0] old_sample_ext;
  logic [63:0] sample_sq;
  logic [63:0] old_sample_sq;
  logic [63:0] sum_sq_next;
  logic [CNT_WIDTH-1:0] count_next;
  logic signed [63:0] mean_next_wide;
  logic signed [63:0] mean_sq_wide;
  logic [63:0] second_moment;
  logic [63:0] variance_next_wide;
  logic [31:0] stddev_next;
  logic signed [63:0] deviation_scaled;
  logic signed [63:0] zscore_next_wide;

  integer i;

  function automatic logic [31:0] isqrt64(input logic [63:0] x);
    logic [31:0] lo;
    logic [31:0] hi;
    logic [31:0] mid;
    logic [32:0] span;
    logic [63:0] square;
    integer k;
    begin
      lo = 32'd0;
      hi = 32'hFFFF_FFFF;
      for (k = 0; k < 32; k = k + 1) begin
        span = {1'b0, hi} - {1'b0, lo} + 33'd1;
        mid = lo + span[32:1];
        square = {32'd0, mid} * {32'd0, mid};
        if (square <= x)
          lo = mid;
        else
          hi = mid - 32'd1;
      end
      isqrt64 = lo;
    end
  endfunction

  always_comb begin
    old_sample = (count == WINDOW_SIZE) ? samples[write_ptr] : 32'sd0;
    count_next = (count < WINDOW_SIZE) ? count + 1'b1 : count;

    sum_next = sum + $signed(sample_in) - $signed(old_sample);
    sample_ext = {{32{sample_in[31]}}, sample_in};
    old_sample_ext = {{32{old_sample[31]}}, old_sample};
    sample_sq = $unsigned(sample_ext * sample_ext);
    old_sample_sq = $unsigned(old_sample_ext * old_sample_ext);
    sum_sq_next = sum_sq + sample_sq - old_sample_sq;

    mean_next_wide = (count_next != 0) ? (sum_next / $signed({1'b0, count_next})) : 64'sd0;
    mean_sq_wide = mean_next_wide * mean_next_wide;
    second_moment = (count_next != 0) ? (sum_sq_next / count_next) : 64'd0;

    if (($signed(second_moment) - mean_sq_wide) > 0)
      variance_next_wide = second_moment - mean_sq_wide;
    else
      variance_next_wide = 64'd0;

    stddev_next = isqrt64(variance_next_wide);
    deviation_scaled = ($signed(sample_in) - mean_next_wide) <<< Z_FRAC_BITS;
    zscore_next_wide = (stddev_next != 0) ? (deviation_scaled / $signed({1'b0, stddev_next})) : 64'sd0;
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      write_ptr        <= '0;
      count            <= '0;
      sum              <= '0;
      sum_sq           <= '0;
      stats_valid      <= 1'b0;
      mean_out         <= '0;
      variance_out     <= '0;
      stddev_out       <= '0;
      zscore_q_out     <= '0;
      origin_cycle_out <= '0;
      for (i = 0; i < WINDOW_SIZE; i = i + 1)
        samples[i] <= '0;
    end else begin
      stats_valid <= 1'b0;
      if (sample_valid) begin
        samples[write_ptr] <= sample_in;
        write_ptr <= (write_ptr == WINDOW_SIZE-1) ? '0 : write_ptr + 1'b1;
        count     <= count_next;
        sum       <= sum_next;
        sum_sq    <= sum_sq_next;

        mean_out         <= mean_next_wide[31:0];
        variance_out     <= variance_next_wide[31:0];
        stddev_out       <= stddev_next;
        zscore_q_out     <= zscore_next_wide[31:0];
        origin_cycle_out <= origin_cycle_in;
        stats_valid      <= (count_next == WINDOW_SIZE);
      end
    end
  end

  assign sample_count = count;

  initial begin
    if (WINDOW_SIZE < 2)
      $error("WINDOW_SIZE must be at least 2");
  end
endmodule
