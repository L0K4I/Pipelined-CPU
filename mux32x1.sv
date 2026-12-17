/**
	mux32x1 takes 32-bit in and 5-bit sel as inputs and returns 1-bit out. 
	in acts as the input signal, and treats each bit as an individual signal.
	sel acts to select which bit of in to return as 'out'.
	This module serves to act as a 32 to 1 mux.
*/
`timescale 1ps/1ps 
module mux32x1 (in, sel, out);
	input logic [31:0] in;
	input logic [4:0] sel;
	output logic out;
	logic upper_out, lower_out;
	
	mux16x1 lower_mux (.in(in[15:0]), .sel(sel[3:0]), .out(lower_out));
	mux16x1 upper_mux (.in(in[31:16]), .sel(sel[3:0]), .out(upper_out));
	mux2x1 out_mux (.in({upper_out, lower_out}), .sel(sel[4]), .out);
endmodule // mux32x1

/** 
	mux32x1_testbench tests all expected, unexpected and edgecase behavior that the mux32x1 system
	implemented may encounter.
*/
module mux32x1_testbench();
	logic [31:0] in;
	logic [4:0] sel;
	logic clk, out;
	mux32x1 dut (.*);
	
	// simulate virtual clock
	parameter CLOCK_PERIOD=100;
	initial begin
	  clk <= 0;
	  forever #(CLOCK_PERIOD/2) clk <= ~clk; // forever toggle the clock
	end // initial
	
	initial begin // max 10 gate delays
		in <= 32'b0; sel <= 0; repeat(6) @(posedge clk); // read 0 from 0 (test selecting lower half)
		in[0] <= 1; sel <= 0; repeat(6) @(posedge clk); // read 1 from 0
		in[1] <= 1; sel <= 0; repeat(6) @(posedge clk); // test changing non-selected signals
		
		in[16] <= 0; sel <= 16; repeat(6) @(posedge clk); // read 0 from 16 (test selecting upper half)
		in[16] <= 1; sel <= 16; repeat(6) @(posedge clk); // read 1 from 16
		in[17] <= 1; sel <= 16; repeat(6) @(posedge clk); // test changing non-selected signals
		$stop;
	end // initial
endmodule // mux32x1_testbench

