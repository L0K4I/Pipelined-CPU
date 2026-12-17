/**
	mux64x32x1 takes 64x32-bit in and 5-bit sel as inputs and returns 64-bit out. 
	in acts as a collection of 32 input registers with 64-bit data.
	sel acts to select which of the 64-bit sequences to return. 
	This module serves to act as a 32-to-1 mux with a 64-bit data out.
*/
`timescale 1ps/1ps 
module mux64x32x1 (in, sel, out);
	input logic [31:0][63:0] in;
	input logic [4:0] sel;
	output logic [63:0] out;
	logic  upper_out, lower_out;
	logic  [63:0][31:0] data;
	
	genvar flip_idx, bit_idx;
	generate
		for (flip_idx = 0; flip_idx < 32; flip_idx++) begin : transpose_a
			for (bit_idx = 0; bit_idx < 64; bit_idx++) begin : transpose_b
				assign data[bit_idx][flip_idx] = in[flip_idx][bit_idx];
			end
		end // for flip_idx
	
		for (bit_idx = 0; bit_idx < 64; bit_idx++) begin : fill_bits
			mux32x1 mux32 (.in(data[bit_idx]), .sel, .out(out[bit_idx]));
		end // for bit_idx
	endgenerate
endmodule // mux64x32x1

/** 
	mux64x32x1_testbench tests all expected, unexpected and edgecase behavior that the mux64x32x1 system
	implemented may encounter.
*/
module mux64x32x1_testbench();
	logic [31:0][63:0] in;
	logic [4:0] sel;
	logic clk;
	logic [63:0] out;
	mux64x32x1 dut (.*);
	
	// simulate virtual clock
	parameter CLOCK_PERIOD=100;
	initial begin
	  clk <= 0;
	  forever #(CLOCK_PERIOD/2) clk <= ~clk; // forever toggle the clock
	end // initial
	
	initial begin // max 11 gate delays (6 clocks)
		in[31:4] <= 0; in[3] <= 64'b10011; in[2] <= 64'b10101; 
		in[1] <= 64'b11111; in[0] <= 64'b11010; sel <= 0; repeat(7) @(posedge clk); // select 11010 from line 0 
		sel <= 1; repeat(7) @(posedge clk); // select 11111 from line 1 
		sel <= 2; repeat(7) @(posedge clk); // select 10101 from line 2 
		sel <= 3; repeat(7) @(posedge clk); // select 10011 from line 3 
		
		in[3] <= 64'b01010; repeat(7) @(posedge clk); // change line 3 data to 01010 while still being read from
		in[2] <= 64'b11111; repeat(7) @(posedge clk); // change line 2 data to 11111 while not being read from (no change)
		$stop;
	end // initial
endmodule // mux64x32x1_testbench

