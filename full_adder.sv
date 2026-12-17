/**
	full_adder takes 1-bit A, B, and C_in as inputs and returns 1-bit C_out and sum. 
	A and B act as the bits to add, and C_in is the carry from another adder to add.
	C_out is the overflow bit and sum is the result.
	This module serves to act as a full adder.
*/
`timescale 1ps/1ps
module full_adder (A, B, C_in, C_out, sum);
	input logic A, B, C_in;
	output logic C_out, sum;
	logic ab, ac, bc;
	
	xor #50 xor_sum (sum, A, B, C_in); // sum
	
	and #50 and_ab (ab, A, B);
	and #50 and_ac (ac, A, C_in);
	and #50 and_bc (bc, B, C_in);
	or #50 or_cout (C_out, ab, ac, bc); // cout
endmodule // full_adder

/** 
	full_adder_testbench tests all expected, unexpected and edgecase behavior that the full_adder system
	implemented may encounter.
*/
module full_adder_testbench ();
	logic A, B, C_in, clk;
	logic C_out, sum;
	full_adder dut (.*);

	// simulate virtual clock
	parameter CLOCK_PERIOD=100;
	initial begin
	  clk <= 0;
	  forever #(CLOCK_PERIOD/2) clk <= ~clk; // forever toggle the clock
	end // initial
	
	initial begin // max delay 2 gates  
		A=0; B=0; C_in=0; repeat(2) @(posedge clk);
		A=0; B=0; C_in=1; repeat(2) @(posedge clk);
		A=0; B=1; C_in=0; repeat(2) @(posedge clk);
		A=0; B=1; C_in=1; repeat(2) @(posedge clk);
		A=1; B=0; C_in=0; repeat(2) @(posedge clk);
		A=1; B=0; C_in=1; repeat(2) @(posedge clk);
		A=1; B=1; C_in=0; repeat(2) @(posedge clk);
		A=1; B=1; C_in=1; repeat(2) @(posedge clk);
		$stop;
	end // initial
endmodule // full_adder_testbench
