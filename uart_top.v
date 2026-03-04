module uart_top(
 input clk,
 input rx,
 output tx
);

wire tx_active_signal;
wire tx_done_signal;
wire data_valid;
wire [7:0] data_out;

uart_tx TX01(
 .clk(clk),
 .data_valid(data_valid),
 .data(data_out),
 .tx_serial(tx),
 .tx_active(tx_active_signal),
 .tx_done(tx_done_signal)
);

uart_rx RX01(
 .clk(clk),
 .rx_serial(rx),
 .data_valid(data_valid),
 .received_byte(data_out)
);

endmodule
