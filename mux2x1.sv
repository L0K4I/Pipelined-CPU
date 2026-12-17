/**
	mux2x1 takes 2-bit in and 1-bit sel as inputs and returns 1-bit out. 
	in acts as a collection of input signals, and sel acts to select between which of the input signals
	to return as 'out'.
	This module serves to act as a 2 to 1 mux.
*/
`timescale 1ps/1ps 
module mux2x1 (in, sel, out);
	input logic [1:0] in;
	input logic sel;
	output logic out;
	logic in0_and, neg_sel, in1_and;
	
	// this block implements the boolean expression (in[1] & sel) | (in[0] & ~sel)
	not #50 not0 (neg_sel, sel);
	and #50 and0 (in0_and, in[0], neg_sel);
	and #50 and1 (in1_and, in[1], sel);
	or #50 or0 (out, in0_and, in1_and); // {1, 0}
endmodule // mux2x1

/** 
	mux2x1_testbench tests all expected, unexpected and edgecase behavior that the mux2x1 system
	implemented may encounter.
*/
module mux2x1_testbench();
	logic [1:0] in;
	logic sel;
	logic clk, out;
	mux2x1 dut (.*);
	
	// simulate virtual clock
	parameter CLOCK_PERIOD=100;
	initial begin
	  clk <= 0;
	  forever #(CLOCK_PERIOD/2) clk <= ~clk; // forever toggle the clock
	end // initial
	
	initial begin // max gate delays 2
		in[0] <= 0; in[1] <= 0; sel <= 0; @(posedge clk); // cover every combination of inputs
		in[0] <= 0; in[1] <= 0; sel <= 1; @(posedge clk);
		in[0] <= 0; in[1] <= 1; sel <= 0; @(posedge clk);
		in[0] <= 0; in[1] <= 1; sel <= 1; @(posedge clk);
		in[0] <= 1; in[1] <= 0; sel <= 0; @(posedge clk);
		in[0] <= 1; in[1] <= 0; sel <= 1; @(posedge clk);
		in[0] <= 1; in[1] <= 1; sel <= 0; @(posedge clk);
		in[0] <= 1; in[1] <= 1; sel <= 1; @(posedge clk);
		@(posedge clk);
		$stop;
	end // initial
endmodule // mux2x1_testbench

