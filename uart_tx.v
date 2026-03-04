module uart_tx #(parameter CLOCKS_PER_BIT = 10417)
(
 input wire clk,
 input wire data_valid,
 input wire [7:0] data,
 output wire tx_active,
 output reg tx_serial,
 output wire tx_done
);

localparam IDLE = 3'b000,
 START = 3'b001,
 DATA = 3'b010,
 STOP = 3'b011,
 STAY = 3'b100;

reg [2:0] current_state = IDLE;
reg [14:0] bit_counter = 0;
reg [2:0] bit_index = 0;
reg [7:0] tx_data = 0;
reg tx_done_flag = 0;
reg tx_active_flag = 0;

always @(posedge clk) begin

 case (current_state)

 IDLE: begin
 tx_serial <= 1'b1;
 tx_done_flag <= 1'b0;
 bit_counter <= 0;
 bit_index <= 0;

 if (data_valid == 1'b1) begin
 tx_active_flag <= 1'b1;
 tx_data <= data;
 current_state <= START;
 end
 else
 current_state <= IDLE;
 end

 START: begin
 tx_serial <= 1'b0;

 if (bit_counter < CLOCKS_PER_BIT - 1) begin
 bit_counter <= bit_counter + 1;
 current_state <= START;
 end
 else begin
 bit_counter <= 0;
 current_state <= DATA;
 end
 end

 DATA: begin
 tx_serial <= tx_data[bit_index];

 if (bit_counter < CLOCKS_PER_BIT - 1) begin
 bit_counter <= bit_counter + 1;
 current_state <= DATA;
 end
 else begin
 bit_counter <= 0;

 if (bit_index < 7) begin
 bit_index <= bit_index + 1;
 current_state <= DATA;
 end
 else begin
 bit_index <= 0;
 current_state <= STOP;
 end
 end
 end

 STOP: begin
 tx_serial <= 1'b1;

 if (bit_counter < CLOCKS_PER_BIT - 1) begin
 bit_counter <= bit_counter + 1;
 current_state <= STOP;
 end
 else begin
 tx_done_flag <= 1'b1;
 bit_counter <= 0;
 current_state <= STAY;
 tx_active_flag <= 1'b0;
 end
 end

 STAY: begin
 tx_done_flag <= 1'b1;
 current_state <= IDLE;
 end

 default: current_state <= IDLE;

 endcase

end

assign tx_active = tx_active_flag;
assign tx_done = tx_done_flag;

endmodule
