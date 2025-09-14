`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 31.07.2025 16:06:43
// Design Name: 
// Module Name: tb_uart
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


module tb_uart;

  // Testbench Parameters
  parameter DBIT = 8;
  parameter SB_TICK = 16;
  parameter DVSR = 163; // Divisor for baud rate
  parameter CLK_PERIOD = 10; // System clock period (10ns = 100MHz)
  
  // Inputs to the DUT (driven by the testbench)
  reg clk;
  reg reset;
  reg rd_uart;
  reg wr_uart;
  reg [DBIT-1:0] w_data;
  // The 'rx' line is special. We connect the transmitter's output to it.

  // Outputs from the DUT (monitored by the testbench)
  wire tx_flag;
  wire rx_flag;
  wire tx;
  wire [DBIT-1:0] r_data;

  // Instantiate the Design Under Test (DUT)
  // We connect the transmitter's output 'tx' directly to the receiver's 'rx'
  // input to create a loopback test.
  uart dut (
    .clk(clk),
    .reset(reset),
    .rd_uart(rd_uart),
    .wr_uart(wr_uart),
    .rx(tx), // Loopback connection: tx -> rx
    .w_data(w_data),
    .tx_flag(tx_flag),
    .rx_flag(rx_flag),
    .tx(tx),
    .r_data(r_data)
  );
  
  // Clock Generation: Create a 100MHz clock signal
  always begin
    clk = 1'b0;
    #(CLK_PERIOD / 2);
    clk = 1'b1;
    #(CLK_PERIOD / 2);
  end

  // Main Test Sequence
  initial begin
    $display("Starting UART Testbench...");

    // 1. Initialize all inputs and apply reset
    reset = 1'b1;
    wr_uart = 1'b0;
    rd_uart = 1'b0;
    w_data = 8'h00;
    
    // Wait for a few clock cycles with reset asserted
    repeat (5) @(posedge clk);
    
    // 2. Release reset
    reset = 1'b0;
    $display("Reset released. System is running.");
    
    // Wait for things to stabilize
    repeat (10) @(posedge clk);

    // 3. TEST CASE 1: Send the character 'A' (ASCII 0x41)
    $display("Test Case 1: Transmitting 'A' (0x41)");
    w_data = 8'h41;
    wr_uart = 1'b1; // Pulse the write command for one clock cycle
    @(posedge clk);
    wr_uart = 1'b0;

    // Wait for the transmitter to finish. The tx_flag goes high when we load
    // data, and goes low when the transmission is complete.
    wait (tx_flag == 1'b0);
    $display("Transmission complete.");

    // 4. TEST CASE 2: Wait for and read the received data
    $display("Waiting to receive data...");
    
    // The rx_flag will go high when the receiver has a new byte
    wait (rx_flag == 1'b1);
    $display("Data received. rx_flag is high.");
    
    // Check if the received data is correct
    if (r_data == 8'h41) begin
      $display("SUCCESS: Received data matches sent data (0x%h)", r_data);
    end else begin
      $display("FAILURE: Received data (0x%h) does not match sent data (0x41)", r_data);
    end
    
    // Pulse the read command to clear the receiver's flag
    rd_uart = 1'b1;
    @(posedge clk);
    rd_uart = 1'b0;
    
    // Give some time before finishing
    repeat (20) @(posedge clk);
    
    $display("Testbench finished.");
    $finish; // End the simulation
  end
endmodule
