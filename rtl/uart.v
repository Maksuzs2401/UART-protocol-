`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.07.2025 19:15:47
// Design Name: 
// Module Name: uart
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module uart(clk,reset,rd_uart,wr_uart,rx,w_data,tx_flag,rx_flag,tx,r_data);
  parameter DBIT=8,SB_TICK=16,DVSR=163,DVSR_BIT=8;
  
  input wire clk,reset;
  input wire rd_uart,wr_uart,rx;
  input wire [7:0]w_data;
  output wire tx_flag, rx_flag,tx;
  output wire [7:0]r_data;
  
  wire tx_done_tick, rx_done_tick;
  wire tick;
  wire [7:0] rx_data_out;
  wire [7:0] tx_buffer_out;
  
  mod_m_counter #(.M(DVSR),.N(DVSR_BIT)) baud_gen_unit
    (.clk(clk),.reset(reset),.q(),.max_tick(tick));
    
  uart_rx #(.DBIT(DBIT),.SB_TICK(SB_TICK)) uart_rx_unit
    (.clk(clk),.rst(reset),.rx(rx),.s_tick(tick),.rx_done_tick(rx_done_tick),
     .dout(rx_data_out));
  
  flag_buf #(.W(DBIT)) rx_buffer_unit (
    .clk(clk),.reset(reset),.set_flag(rx_done_tick),.clr_flag(rd_uart),
    .din(rx_data_out),.dout(r_data),.flag(rx_flag));
  
  flag_buf #(.W(DBIT)) tx_buffer_unit (
    .clk(clk),.reset(reset),.set_flag(wr_uart),.clr_flag(tx_done_tick),
    .din(w_data),.dout(tx_buffer_out),.flag(tx_flag));
  
  uart_tx #(.DBIT(DBIT),.SB_TICK(SB_TICK)) uart_tx_unit
    (.clk(clk),.reset(reset),.tx_start(tx_flag),.s_tick(tick),
     .din(tx_buffer_out),.tx_done_tick(tx_done_tick),.tx(tx));
  
endmodule
