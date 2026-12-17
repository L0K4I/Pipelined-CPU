module lsl2 (in, out);
	input logic [63:0] in;
	output logic [63:0] out;
	assign out[1:0] = 2'b0;

	genvar i;
	generate
		for (i = 0; i < 62; i++) begin : shift
			assign out[i + 2] = in[i];
		end
	endgenerate
endmodule // lsl2

module lsl2_testbench();
	parameter delay = 50;
	initial $timeformat(-9, 2, " ns", 10);
	
	logic [63:0] in;
	logic [63:0] out;

	integer i;
	lsl2 dut (.*);
	
	initial begin
		$display("%t testing 2-bit left shifter", $time);
		for (i=0; i<64; i++) begin
			in = $random();
			#(delay);
			assert(out == 4 * in);
		end
	end // initial
endmodule // lsl2_testbench