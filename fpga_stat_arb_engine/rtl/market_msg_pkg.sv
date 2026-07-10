package market_msg_pkg;
  // 128-bit educational market-data message format:
  // [127:120] message type
  // [119:104] symbol ID
  // [103:72]  price in integer ticks
  // [71:40]   quantity
  // [39:8]    source timestamp / sequence tag
  // [7:0]     flags
  typedef enum logic [7:0] {
    MSG_BID_UPDATE = 8'h01,
    MSG_ASK_UPDATE = 8'h02,
    MSG_BID_CANCEL = 8'h03,
    MSG_ASK_CANCEL = 8'h04,
    MSG_BID_EXEC   = 8'h05,
    MSG_ASK_EXEC   = 8'h06
  } msg_type_t;

  typedef enum logic [1:0] {
    SIGNAL_FLAT  = 2'b00,
    SIGNAL_LONG  = 2'b01,
    SIGNAL_SHORT = 2'b10
  } signal_t;
endpackage
