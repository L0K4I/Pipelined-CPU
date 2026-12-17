/**
	D_FFx5 takes 5-bit D and 1-bit clk, reset, enable as inputs and returns 5-bit Q.
	clk acts as a system clock. reset sets contents of the register to 0. enable is a write
	enable signal for the register.
	This module serves to act as a 5-bit register.
*/
`timescale 1ps/1ps
module D_FFx5 (clk, reset, enable, D, Q);
	input logic clk, reset, enable;
	input	logic [4:0] D;
	output logic [4:0] Q;
	
	genvar bit_idx;
	generate
		for (bit_idx = 0; bit_idx < 5; bit_idx++) begin : instantiate_reg
			wire d_in;
			mux2x1 select (.in({D[bit_idx], Q[bit_idx]}), .sel(enable), .out(d_in));
			D_FF register_ff (.q(Q[bit_idx]), .d(d_in), .reset, .clk);
		end // for bit_idx
	endgenerate
endmodule // D_FFx5

/** 
	D_FFx5_testbench tests all expected, unexpected and edgecase behavior that the D_FFx5 system
	implemented may encounter.
*/
module D_FFx5_testbench();
	logic clk, reset, enable;
	logic	[4:0] D;
	logic [4:0] Q;
	D_FFx5 dut (.*);
	
	// simulate virtual clock
	parameter CLOCK_PERIOD=100;
	initial begin
	  clk <= 0;
	  forever #(CLOCK_PERIOD/2) clk <= ~clk; // forever toggle the clock
	end // initial
	
	initial begin // max delay 3 gates (150) (2 clocks)
		reset <= 1; enable <= 0; D <= 8; @(posedge clk); #1; // reset + setup
		reset <= 0; D <= 8; @(posedge clk); #1; // set to 8
		enable <= 1;  @(posedge clk); #1;
		enable <= 0; reset <= 0; D <= 16; @(posedge clk); #1;// test enable off
		enable <= 0; repeat(2) @(posedge clk); #1;
		reset <= 0; D <= 16; @(posedge clk); #1;// set to 16
		enable <= 1; repeat(2) @(posedge clk); #1;
		reset <= 1; enable <= 1; D <= 16; @(posedge clk); #1; // reset with contents
		@(posedge clk);
		$stop;
	end // initial
endmodule // D_FFx5_testbench