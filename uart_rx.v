module uart_rx #(parameter CLOCKS_PER_BIT = 10417)
(
 input wire clk,
 input wire rx_serial,
 output wire data_valid,
 output wire [7:0] received_byte
);

localparam IDLE = 3'b000,
 START = 3'b001,
 DATA = 3'b010,
 STOP = 3'b011,
 STAY = 3'b100;

reg sync_temp_bit = 1'b1;
reg sampled_bit = 1'b1;

reg rx_data_valid = 0;
reg [14:0] clock_counter = 0;
reg [2:0] bit_index = 0;
reg [7:0] rx_byte = 0;
reg [2:0] current_state = IDLE;

always @(posedge clk) begin
 sync_temp_bit <= rx_serial;
 sampled_bit <= sync_temp_bit;
end

always @(posedge clk) begin
 case (current_state)

 IDLE: begin
 rx_data_valid <= 1'b0;
 clock_counter <= 0;
 bit_index <= 0;

 if (sampled_bit == 1'b0)
 current_state <= START;
 else
 current_state <= IDLE;
 end

 START: begin
 if (clock_counter == (CLOCKS_PER_BIT - 1)/2) begin
 if (sampled_bit == 1'b0) begin
 clock_counter <= 0;
 current_state <= DATA;
 end
 else
 current_state <= IDLE;
 end
 else begin
 clock_counter <= clock_counter + 1;
 current_state <= START;
 end
 end

 DATA: begin
 if (clock_counter < CLOCKS_PER_BIT - 1) begin
 clock_counter <= clock_counter + 1;
 current_state <= DATA;
 end
 else begin
 clock_counter <= 0;
 rx_byte[bit_index] <= sampled_bit;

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
 if (clock_counter < CLOCKS_PER_BIT - 1) begin
 clock_counter <= clock_counter + 1;
 current_state <= STOP;
 end
 else begin
 rx_data_valid <= 1'b1;
 clock_counter <= 0;
 current_state <= STAY;
 end
 end

 STAY: begin
 current_state <= IDLE;
 rx_data_valid <= 1'b0;
 end

 default: current_state <= IDLE;

 endcase
end

assign data_valid = rx_data_valid;
assign received_byte = rx_byte;

endmodule
