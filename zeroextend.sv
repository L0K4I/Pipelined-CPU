`timescale 1ps/1ps
module zeroextend #(parameter BITCOUNT = 64)(in, out);
	input logic [BITCOUNT-1:0] in;
	output logic [63:0] out;

	genvar i;
	generate
		for (i = 0; i < BITCOUNT; i++) begin : repeatin
			assign out[i] = in[i];
		end

		for (i = BITCOUNT; i < 64; i++) begin : extend
			assign out[i] = 0;
		end
	endgenerate
endmodule // zeroextend

module zeroextend_testbench #(parameter BITCOUNT = 16)();
	parameter delay = 50;
	initial $timeformat(-9, 2, " ns", 10);

	logic [BITCOUNT-1:0] in;
	logic [63:0] out;	
	
	integer i;
	zeroextend #(.BITCOUNT(BITCOUNT)) dut (.*);
	
	initial begin
		$display("%t testing zero-extender", $time);
		for (i=0; i<64; i++) begin
			in = $random();
			#(delay);
			assert(in == out);
		end
	end // initial
endmodule // zeroextend_testbench