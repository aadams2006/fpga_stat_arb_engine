module signal_engine #(
    parameter integer Z_FRAC_BITS = 8,
    parameter integer ENTRY_Z_X100 = 200
) (
    input  logic                    stats_valid,
    input  logic signed [31:0]      zscore_q,
    output logic                    signal_valid,
    output logic [1:0]              signal
);
  import market_msg_pkg::*;

  localparam logic signed [31:0] ENTRY_THRESHOLD_Q =
      (ENTRY_Z_X100 * (1 << Z_FRAC_BITS)) / 100;

  always_comb begin
    signal_valid = stats_valid;
    signal = SIGNAL_FLAT;
    if (stats_valid) begin
      if (zscore_q >= ENTRY_THRESHOLD_Q)
        signal = SIGNAL_SHORT;
      else if (zscore_q <= -ENTRY_THRESHOLD_Q)
        signal = SIGNAL_LONG;
    end
  end
endmodule
