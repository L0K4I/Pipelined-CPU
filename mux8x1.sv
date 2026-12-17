/**
	mux8x1 takes 8-bit in and 3-bit sel as inputs and returns 1-bit out. 
	in act as a collection of input signals, and sel acts to select between which of the input signals
	to return as 'out'.
	This module serves to act as a 8 to 1 mux.
*/
`timescale 1ps/1ps 
module mux8x1 (in, sel, out);
	input logic [7:0] in;
	input logic [2:0] sel;
	output out;
	logic upper_out, lower_out;
	
	mux4x1 lower_mux (.in(in[3:0]), .sel(sel[1:0]), .out(lower_out));
	mux4x1 upper_mux (.in(in[7:4]), .sel(sel[1:0]), .out(upper_out));
	mux2x1 out_mux (.in({upper_out, lower_out}), .sel(sel[2]), .out);
endmodule // mux8x1

/** 
	mux8x1_testbench tests all expected, unexpected and edgecase behavior that the mux8x1 system
	implemented may encounter.
*/
module mux8x1_testbench();
	logic [7:0] in;
	logic [2:0] sel;
	logic clk, out;
	mux8x1 dut (.*);
	
	// simulate virtual clock
	parameter CLOCK_PERIOD=100;
	initial begin
	  clk <= 0;
	  forever #(CLOCK_PERIOD/2) clk <= ~clk; // forever toggle the clock
	end // initial
	
	initial begin // max 6 gate delays
		in <= 8'b0; sel <= 0; repeat(4) @(posedge clk); // read 0 from 0 (test selecting lower half)
		in[0] <= 1; sel <= 0; repeat(4) @(posedge clk); // read 1 from 0
		in[1] <= 1; sel <= 0; repeat(4) @(posedge clk); // test changing non-selected signals
		
		in[7] <= 0; sel <= 7; repeat(4) @(posedge clk); // read 0 from 7 (test selecting upper half)
		in[7] <= 1; sel <= 7; repeat(4) @(posedge clk); // read 1 from 7
		in[6] <= 1; sel <= 7; repeat(4) @(posedge clk); // test changing non-selected signals
		$stop;
	end // initial
endmodule // mux8x1_testbench

