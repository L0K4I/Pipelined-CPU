/**
	mux4x1 takes 4-bit in and 2-bit sel as inputs and returns 1-bit out. 
	in acts as a collection of input signals, and sel acts to select between which of the input signals
	to return as 'out'.
	This module serves to act as a 4 to 1 mux.
*/
`timescale 1ps/1ps 
module mux4x1 (in, sel, out);
	input logic [3:0] in;
	input logic [1:0] sel;
	output logic out;
	logic upper_out, lower_out;
	
	mux2x1 lower_mux (.in(in[1:0]), .sel(sel[0]), .out(lower_out));
	mux2x1 upper_mux (.in(in[3:2]), .sel(sel[0]), .out(upper_out));
	mux2x1 out_mux (.in({upper_out, lower_out}), .sel(sel[1]), .out);
endmodule // mux4x1

/** 
	mux4x1_testbench tests all expected, unexpected and edgecase behavior that the mux4x1 system
	implemented may encounter.
*/
module mux4x1_testbench();
	logic [3:0] in;
	logic [1:0] sel;
	logic clk, out;
	mux4x1 dut (.*);
	
	// simulate virtual clock
	parameter CLOCK_PERIOD=100;
	initial begin
	  clk <= 0;
	  forever #(CLOCK_PERIOD/2) clk <= ~clk; // forever toggle the clock
	end // initial
	
	initial begin // max 4 gate delays
		in <= 4'b0; sel <= 0; repeat(3) @(posedge clk); // read 0 from 0 (test selecting lower half)
		in[0] <= 1; sel <= 0; repeat(3) @(posedge clk); // read 1 from 0
		in[1] <= 1; sel <= 0; repeat(3) @(posedge clk); // test changing non-selected signals
		
		in[2] <= 0; sel <= 2; repeat(3) @(posedge clk); // read 0 from 2 (test selecting upper half)
		in[2] <= 1; sel <= 2; repeat(3) @(posedge clk); // read 1 from 2
		in[3] <= 1; sel <= 2; repeat(3) @(posedge clk); // test changing non-selected signals
		$stop;
	end // initial
endmodule // mux4x1_testbench

