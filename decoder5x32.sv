/**
	decoder5x32 takes 5-bit in and 1-bit enable as inputs and returns 32-bit out.
	enable acts to turn on decoder functionality. If enable is 0, out is forced to 0.	
	in acts to select which bit of out turns to 1. For example, if in is 5, the 5th bit of out is 1.
	This module serves to act as a 5 to 32 decoder.
*/
`timescale 1ps/1ps
module decoder5x32 (enable, in, out);
	input logic enable;
	input logic [4:0] in;
	output logic [31:0] out;

	genvar out_idx, in_idx;
	generate
		for (out_idx = 0; out_idx < 32; out_idx++) begin : select_out
			wire select_internal, select;
			wire [4:0] equal;
			
			for (in_idx = 0; in_idx < 5; in_idx++) begin : check_idx
				xnor #50 xnor_eq (equal[in_idx], in[in_idx], out_idx[in_idx]);
			end // for out_idx
			
			and #50 and_eq1 (select_internal, equal[0], equal[1], equal[2], equal[3]);
			and #50 and_eq2 (select, select_internal, equal[4]);
			and #50 and_out (out[out_idx], enable, select);
		end // for in_idx
	endgenerate
endmodule // decoder5x32

/** 
	decoder5x32_testbench tests all expected, unexpected and edgecase behavior that the decoder5x32 system
	implemented may encounter.
*/
module decoder5x32_testbench();
	logic clk, enable;
	logic [4:0] in;
	logic [31:0] out;
	decoder5x32 dut (.*);
	
	// simulate virtual clock
	parameter CLOCK_PERIOD=100;
	initial begin
	  clk <= 0;
	  forever #(CLOCK_PERIOD/2) clk <= ~clk; // forever toggle the clock
	end // initial
	
	initial begin // max 3 gate delays
		enable <= 0; in <= 1; repeat(3) @(posedge clk); // setup
		enable <= 1; in <= 5; repeat(3) @(posedge clk); // set bit 5
		enable <= 1; in <= 30; repeat(3) @(posedge clk); // set bit 30
		enable <= 1; in <= 0; repeat(3) @(posedge clk); // set bit 0
		enable <= 1; in <= 16; repeat(3) @(posedge clk); // set bit 16
		enable <= 0; in <= 30; repeat(3) @(posedge clk); // test decoding when not enabled
		enable <= 0; in <= 0; repeat(3) @(posedge clk); 
		enable <= 0; in <= 16; repeat(3) @(posedge clk); 
		$stop;
	end // initial
endmodule // decoder5x32_testbench


