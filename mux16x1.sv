/**
	mux16x1 takes 16-bit in and 4-bit sel as inputs and returns 1-bit out. 
	in acts as the input signal, and treats each bit as an individual signal.
	sel acts to select which bit of in to return as 'out'.
	This module serves to act as a 16 to 1 mux.
*/
`timescale 1ps/1ps 
module mux16x1 (in, sel, out);
	input logic [15:0] in;
	input logic [3:0] sel;
	output logic out;
	logic upper_out, lower_out;
	
	mux8x1 lower_mux (.in(in[7:0]), .sel(sel[2:0]), .out(lower_out));
	mux8x1 upper_mux (.in(in[15:8]), .sel(sel[2:0]), .out(upper_out));
	mux2x1 out_mux (.in({upper_out, lower_out}), .sel(sel[3]), .out);
endmodule // mux16x1

/** 
	mux16x1_testbench tests all expected, unexpected and edgecase behavior that the mux16x1 system
	implemented may encounter.
*/
module mux16x1_testbench();
	logic [15:0] in;
	logic [3:0] sel;
	logic clk, out;
	mux16x1 dut (.*);
	
	// simulate virtual clock
	parameter CLOCK_PERIOD=100;
	initial begin
	  clk <= 0;
	  forever #(CLOCK_PERIOD/2) clk <= ~clk; // forever toggle the clock
	end // initial
	
	initial begin // max 8 gate delays
		in <= 16'b0; sel <= 0; repeat(5) @(posedge clk); // read 0 from 0 (test selecting lower half)
		in[0] <= 1; sel <= 0; repeat(5) @(posedge clk); // read 1 from 0
		in[1] <= 1; sel <= 0; repeat(5) @(posedge clk); // test changing non-selected signals
		
		in[8] <= 0; sel <= 8; repeat(5) @(posedge clk); // read 0 from 8 (test selecting upper half)
		in[8] <= 1; sel <= 8; repeat(5) @(posedge clk); // read 1 from 8
		in[9] <= 1; sel <= 8; repeat(5) @(posedge clk); // test changing non-selected signals
		$stop;
	end // initial
endmodule // mux16x1_testbench

