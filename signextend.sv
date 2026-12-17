`timescale 1ps/1ps
module signextend #(parameter BITCOUNT = 64)(in, out);
	input logic [BITCOUNT-1:0] in;
	output logic [63:0] out;
	logic sign;
	assign sign = in[BITCOUNT - 1];

	genvar i;
	generate
		for (i = 0; i < BITCOUNT; i++) begin : repeatin
			assign out[i] = in[i];
		end

		for (i = BITCOUNT; i < 64; i++) begin : extend
			assign out[i] = sign;
		end
	endgenerate
endmodule // signextend

module signextend_testbench #(parameter BITCOUNT = 16)();
	parameter delay = 50;
	initial $timeformat(-9, 2, " ns", 10);

	logic [BITCOUNT-1:0] in;
	logic [63:0] out;
	integer i;
	signextend #(.BITCOUNT(BITCOUNT)) dut (.*);

	initial begin
		$display("%t testing sign-extender", $time);
		for (i=0; i<64; i++) begin
			in = $random();
			in[BITCOUNT-1] = 0;
			#(delay);
			assert(in == out[15:0] && 0 == out[63:16]);
			in[BITCOUNT-1] = 1;
			#(delay);
			assert(in == out[15:0] && {48{1'b1}} == out[63:16]);
		end
	end // initial
endmodule // signextend_testbench