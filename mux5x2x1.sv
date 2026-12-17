/**
	mux5x2x1 takes 5x2-bit in and 1-bit sel as inputs and returns 5-bit out. 
	in acts as a collection of 2 input registers with 5-bit data.
	sel acts to select which of the 5-bit sequences to return. 
	This module serves to act as a 2-to-1 mux with a 5-bit data out.
*/
`timescale 1ps/1ps 
module mux5x2x1 (in, sel, out);
	input logic [1:0][4:0] in;
	input logic sel;
	output logic [4:0] out;
	
	genvar bit_idx;
	generate
		for (bit_idx = 0; bit_idx < 5; bit_idx++) begin : fill
			mux2x1 mux2 (.in({in[1][bit_idx], in[0][bit_idx]}), .sel, .out(out[bit_idx]));
		end // for bit_idx
	endgenerate
endmodule // mux5x2x1

/** 
	mux5x2x1_testbench tests all expected, unexpected and edgecase behavior that the mux5x2x1 system
	implemented may encounter.
*/
module mux5x2x1_testbench();
	parameter delay = 300;
	initial $timeformat(-9, 2, " ns", 10);

	logic [1:0][4:0] in;
	logic sel;
	logic [4:0] out;
	integer i;
	mux5x2x1 dut (.*);
	
	initial begin
		$display("%t testing 5-bit 2x1 mux", $time);
		for (i=0; i<64; i++) begin
			in[0] = {$random(), $random()};
			in[1] = {$random(), $random()};
			sel = $random();
			#(delay);
			assert(out == in[sel]);
		end
	end // initial
endmodule // mux5x2x1_testbench

