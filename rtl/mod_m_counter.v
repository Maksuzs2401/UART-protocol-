`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.07.2025 19:40:51
// Design Name: 
// Module Name: mod_m_counter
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


module mod_m_counter #(parameter N=8,M=163)(
  input wire clk,reset,
  output wire max_tick,
  output wire [N-1:0]q);
  reg [N-1:0]r_reg;
  wire [N-1:0]r_next;
  
  always @(posedge clk, posedge reset)
    begin
      if(reset)
        r_reg<=0;
      else
        r_reg<=r_next;
    end
  assign r_next=(r_reg==(M-1)) ? 0:r_reg+1;
  assign q=r_reg;
  assign max_tick=(r_reg==(M-1)) ? 1'b1:1'b0;
  
endmodule
