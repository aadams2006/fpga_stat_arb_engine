`timescale 1ns/1ps

module fpga_stat_arb_top_tb;
  import market_msg_pkg::*;

  logic clk = 0;
  logic rst_n = 0;
  logic s_valid = 0;
  logic s_ready;
  logic [127:0] s_data = '0;
  logic signal_valid;
  logic [1:0] signal;
  logic signed [31:0] spread_out;
  logic signed [31:0] mean_out;
  logic [31:0] variance_out;
  logic [31:0] stddev_out;
  logic signed [31:0] zscore_q_out;
  logic [31:0] latency_cycles;
  logic [$clog2(5)-1:0] sample_count;

  fpga_stat_arb_top #(
      .WINDOW_SIZE(4),
      .ENTRY_Z_X100(100)
  ) dut (.*);

  always #2 clk = ~clk;

  function automatic [127:0] pack_msg(
      input logic [7:0] kind,
      input logic [15:0] symbol,
      input logic [31:0] price,
      input logic [31:0] qty,
      input logic [31:0] stamp
  );
    pack_msg = {kind, symbol, price, qty, stamp, 8'h00};
  endfunction

  task automatic send_msg(
      input logic [7:0] kind,
      input logic [15:0] symbol,
      input logic [31:0] price,
      input logic [31:0] qty
  );
    begin
      @(negedge clk);
      s_data  <= pack_msg(kind, symbol, price, qty, 0);
      s_valid <= 1'b1;
      @(negedge clk);
      s_valid <= 1'b0;
      s_data  <= '0;
    end
  endtask

  initial begin
    repeat (3) @(posedge clk);
    rst_n <= 1'b1;

    send_msg(MSG_BID_UPDATE, 1, 99, 100);
    send_msg(MSG_ASK_UPDATE, 1, 101, 100);
    send_msg(MSG_BID_UPDATE, 2, 99, 100);
    send_msg(MSG_ASK_UPDATE, 2, 101, 100);

    // Fill the four-sample window, then create a positive spread shock.
    send_msg(MSG_BID_UPDATE, 1, 99, 100);
    send_msg(MSG_ASK_UPDATE, 1, 101, 100);
    send_msg(MSG_BID_UPDATE, 1, 99, 100);
    send_msg(MSG_ASK_UPDATE, 1, 111, 100);

    repeat (10) @(posedge clk);
    $display("signal_valid=%0d signal=%0d spread=%0d mean=%0d z_q=%0d latency=%0d",
             signal_valid, signal, spread_out, mean_out, zscore_q_out, latency_cycles);
    $finish;
  end

  always @(posedge clk) begin
    if (signal_valid)
      $display("SIGNAL t=%0t signal=%0d spread=%0d mean=%0d z=%f latency_cycles=%0d",
               $time, signal, spread_out, mean_out, $itor(zscore_q_out)/256.0, latency_cycles);
  end
endmodule
