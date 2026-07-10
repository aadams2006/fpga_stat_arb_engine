module pair_spread #(
    // Q16.16 hedge ratio. 65536 represents beta = 1.0.
    parameter logic [31:0] BETA_Q16 = 32'd65536
) (
    input  logic [31:0] bid_a,
    input  logic [31:0] ask_a,
    input  logic [31:0] bid_b,
    input  logic [31:0] ask_b,
    output logic [31:0] mid_a,
    output logic [31:0] mid_b,
    output logic signed [31:0] spread
);
  logic [32:0] midpoint_a_sum;
  logic [32:0] midpoint_b_sum;
  logic [63:0] beta_product;
  logic [31:0] beta_mid_b;

  always_comb begin
    midpoint_a_sum = {1'b0, bid_a} + {1'b0, ask_a};
    midpoint_b_sum = {1'b0, bid_b} + {1'b0, ask_b};
    mid_a = midpoint_a_sum[32:1];
    mid_b = midpoint_b_sum[32:1];

    beta_product = mid_b * BETA_Q16;
    beta_mid_b   = beta_product[47:16];
    spread       = $signed(mid_a) - $signed(beta_mid_b);
  end
endmodule
