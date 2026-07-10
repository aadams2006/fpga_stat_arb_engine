module top_of_book (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        event_valid,
    input  logic [7:0]  msg_type,
    input  logic [31:0] price_ticks,
    input  logic [31:0] quantity,
    output logic [31:0] bid_price,
    output logic [31:0] ask_price,
    output logic [31:0] bid_qty,
    output logic [31:0] ask_qty,
    output logic        bid_valid,
    output logic        ask_valid
);
  import market_msg_pkg::*;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      bid_price <= '0;
      ask_price <= '0;
      bid_qty   <= '0;
      ask_qty   <= '0;
      bid_valid <= 1'b0;
      ask_valid <= 1'b0;
    end else if (event_valid) begin
      unique case (msg_type)
        MSG_BID_UPDATE: begin
          bid_price <= price_ticks;
          bid_qty   <= quantity;
          bid_valid <= (quantity != 0);
        end
        MSG_ASK_UPDATE: begin
          ask_price <= price_ticks;
          ask_qty   <= quantity;
          ask_valid <= (quantity != 0);
        end
        MSG_BID_CANCEL: begin
          bid_qty   <= '0;
          bid_valid <= 1'b0;
        end
        MSG_ASK_CANCEL: begin
          ask_qty   <= '0;
          ask_valid <= 1'b0;
        end
        MSG_BID_EXEC: begin
          if (quantity >= bid_qty) begin
            bid_qty   <= '0;
            bid_valid <= 1'b0;
          end else begin
            bid_qty <= bid_qty - quantity;
          end
        end
        MSG_ASK_EXEC: begin
          if (quantity >= ask_qty) begin
            ask_qty   <= '0;
            ask_valid <= 1'b0;
          end else begin
            ask_qty <= ask_qty - quantity;
          end
        end
        default: ;
      endcase
    end
  end
endmodule
