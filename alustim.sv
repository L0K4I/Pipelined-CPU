// Test bench for ALU
`timescale 1ns/10ps

// Meaning of signals in and out of the ALU:

// Flags:
// negative: whether the result output is negative if interpreted as 2's comp.
// zero: whether the result output was a 64-bit zero.
// overflow: on an add or subtract, whether the computation overflowed if the inputs are interpreted as 2's comp.
// carry_out: on an add or subtract, whether the computation produced a carry-out.

// cntrl			Operation						Notes:
// 000:			result = B						value of overflow and carry_out unimportant
// 010:			result = A + B
// 011:			result = A - B
// 100:			result = bitwise A & B		value of overflow and carry_out unimportant
// 101:			result = bitwise A | B		value of overflow and carry_out unimportant
// 110:			result = bitwise A XOR B	value of overflow and carry_out unimportant

module alustim();

	parameter delay = 100000;

	logic		[63:0]	A, B;
	logic		[2:0]		cntrl;
	logic		[63:0]	result;
	logic					negative, zero, overflow, carry_out ;

	parameter ALU_PASS_B=3'b000, ALU_ADD=3'b010, ALU_SUBTRACT=3'b011, ALU_AND=3'b100, ALU_OR=3'b101, ALU_XOR=3'b110;
	

	alu dut (.A, .B, .cntrl, .result, .negative, .zero, .overflow, .carry_out);

	// Force %t's to print in a nice format.
	initial $timeformat(-9, 2, " ns", 10);

	integer i;
	logic [63:0] test_val;
	initial begin
		$display("%t testing PASS_B operations", $time);
		cntrl = ALU_PASS_B;
		for (i=0; i<100; i++) begin
			A = $random(); B = $random();
			#(delay);
			assert(result == B && negative == B[63] && zero == (B == '0));
		end
		
		/* ADDITION TESTING */
		$display("%t testing positive+positive addition", $time);
		cntrl = ALU_ADD;
		for (i=1; i<50; i++) begin
			A = 100*i; B = 5*i;
			#(delay);
			assert(result == (105*i) && carry_out == 0 && overflow == 0 && negative == 0 && zero == 0);
		end
	
		$display("%t testing negative+negative addition", $time);
		cntrl = ALU_ADD;
		for (i=1; i<50; i++) begin
			A = -100*i; B = -5*i;
			#(delay);
			assert(result == (-105*i) && carry_out == 1 && overflow == 0 && negative == 1 && zero == 0);
		end
		
		$display("%t testing zero+zero addition", $time);
		cntrl = ALU_ADD;
		A = 64'h0; B = 64'h0;
		#(delay);
		assert(result == 64'h0 && carry_out == 0 && overflow == 0 && negative == 0 && zero == 1);
		
		
		$display("%t testing mixed positive addition", $time);
		cntrl = ALU_ADD;
		for (i=1; i<50; i++) begin
			A = 100*i; B = -5*i;
			#(delay);
			assert(result == (95*i) && carry_out == 1 && overflow == 0 && negative == 0 && zero == 0);
		end
		
		$display("%t testing mixed negative addition", $time);
		cntrl = ALU_ADD;
		for (i=1; i<50; i++) begin
			A = 5*i; B = -100*i;
			#(delay);
			assert(result == (-95*i) && carry_out == 0 && overflow == 0 && negative == 1 && zero == 0);
		end
		
		$display("%t testing zero sum addition", $time);
		cntrl = ALU_ADD;
		for (i=-25; i<25; i += 2) begin
			A = i; B = -i;
			#(delay);
			assert(result == 0 && carry_out == 1 && overflow == 0 && negative == 0 && zero == 1);
		end
		
		$display("%t testing negative+negative overflow addition", $time);
		cntrl = ALU_ADD;
		for (i=1; i<50; i++) begin
			A = 64'h8000000000000000; B = 64'h8000000000000000 + i;
			#(delay);
			assert(result == (A + B) && carry_out == 1 && overflow == 1 && negative == 0 && zero == 0);
		end
		
		$display("%t testing positive+positive overflow addition", $time);
		cntrl = ALU_ADD;
		for (i=1; i<50; i++) begin
			A = 64'h7FFFFFFFFFFFFFFF; B = 64'h7FFFFFFFFFFFFFFF - i;
			#(delay);
			assert(result == (A + B) && carry_out == 0 && overflow == 1 && negative == 1 && zero == 0);
		end
		
		/* SUBTRACTION TESTING */
		$display("%t testing positive-positive subtraction", $time);
		cntrl = ALU_SUBTRACT;
		for (i=1; i<50; i++) begin
			A = 100*i; B = 5*i;
			#(delay);
			assert(result == (95*i) && carry_out == 1 && overflow == 0 && negative == 0 && zero == 0);
		end
	
		$display("%t testing negative-negative subtraction", $time);
		cntrl = ALU_SUBTRACT;
		for (i=1; i<50; i++) begin
			A = -100*i; B = -5*i;
			#(delay);
			assert(result == (-95*i) && carry_out == 0 && overflow == 0 && negative == 1 && zero == 0);
		end
		
		$display("%t testing zero-zero subtraction", $time);
		cntrl = ALU_SUBTRACT;
		A = 64'h0; B = 64'h0;
		#(delay);
		assert(result == 64'h0 && carry_out == 0 && overflow == 0 && negative == 0 && zero == 1);
		
		
		$display("%t testing mixed positive subtraction", $time);
		cntrl = ALU_SUBTRACT;
		for (i=1; i<50; i++) begin
			A = 100*i; B = -5*i;
			#(delay);
			assert(result == (105*i) && carry_out == 0 && overflow == 0 && negative == 0 && zero == 0);
		end
		
		$display("%t testing mixed negative subtraction", $time);
		cntrl = ALU_SUBTRACT;
		for (i=1; i<50; i++) begin
			A = -5*i; B = 100*i;
			#(delay);
			assert(result == (-105*i) && carry_out == 1 && overflow == 0 && negative == 1 && zero == 0);
		end
		
		$display("%t testing zero sum subtraction", $time);
		cntrl = ALU_SUBTRACT;
		for (i=-25; i<25; i += 2) begin
			A = i; B = i;
			#(delay);
			assert(result == 0 && carry_out == 1 && overflow == 0 && negative == 0 && zero == 1);
		end
		
		$display("%t testing negative-positive overflow subtraction", $time);
		cntrl = ALU_SUBTRACT;
		for (i=1; i<50; i++) begin
			A = 64'h8000000000000000; B = 5*i; 
			#(delay);
			assert(result == (A - B) && carry_out == 1 && overflow == 1 && negative == 0 && zero == 0);
		end
		
		$display("%t testing positive-negative overflow subtraction", $time);
		cntrl = ALU_SUBTRACT;
		for (i=1; i<50; i++) begin
			A = 64'h7FFFFFFFFFFFFFFF; B = -5*i;
			#(delay);
			assert(result == (A - B) && carry_out == 0 && overflow == 1 && negative == 1 && zero == 0);
		end
		
		/* AND TESTING */
		$display("%t testing equal input and", $time);
		cntrl = ALU_AND;
		for (i=1; i<50; i++) begin
			A = $random(); B = A;
			#(delay);
			assert(result == A && carry_out == 0 && overflow == 0 && negative == A[63] && zero == (A == 0));
		end
		
		$display("%t testing opposite input and", $time);
		cntrl = ALU_AND;
		for (i=1; i<50; i++) begin
			A = $random(); B = ~A;
			#(delay);
			assert(result == 0 && carry_out == 0 && overflow == 0 && negative == 0 && zero == 1);
		end
		
		$display("%t testing zero-zero and", $time);
		cntrl = ALU_AND;
		A = 0; B = 0;
		#(delay);
		assert(result == 0 && carry_out == 0 && overflow == 0 && negative == 0 && zero == 1);
		
		$display("%t testing bitmasked and", $time);
		cntrl = ALU_AND;
		for (i=1; i<50; i++) begin
			A = 64'h00000000000000FF; B = $random();
			#(delay);
			assert(result == ({56'b0, B[7:0]}) && carry_out == 0 && overflow == 0 && negative == 0 && zero == (B[7:0] == 0));
		end
		
		$display("%t testing bitmasked-zero and", $time);
		cntrl = ALU_AND;
		for (i=1; i<50; i++) begin
			A = 64'h0; B = $random();
			#(delay);
			assert(result == 0 && carry_out == 0 && overflow == 0 && negative == 0 && zero == 1);
		end
		
		/* OR TESTING */
		$display("%t testing equal input or", $time);
		cntrl = ALU_OR;
		for (i=0; i<50; i++) begin
			A = $random(); B = A;
			#(delay);
			assert(result == A && carry_out == 0 && overflow == 0 && negative == A[63] && zero == (A == 0));
		end
		
		$display("%t testing opposite input or", $time);
		cntrl = ALU_OR;
		for (i=0; i<50; i++) begin
			A = $random(); B = ~A;
			#(delay);
			assert(result == 64'hFFFFFFFFFFFFFFFF && carry_out == 0 && overflow == 0 && negative == 1 && zero == 0);
		end
		
		$display("%t testing zero-zero or", $time);
		cntrl = ALU_OR;
		A = 0; B = 0;
		#(delay);
		assert(result == 0 && carry_out == 0 && overflow == 0 && negative == 0 && zero == 1);
		
		$display("%t testing bitmask or", $time);
		cntrl = ALU_OR;
		for (i=0; i<50; i++) begin
			A = 64'h00000000000000FF; B = $random();
			#(delay);
			assert(result == ({B[63:8], {8{1'b1}}}) && carry_out == 0 && overflow == 0 && negative == B[63] && zero == 0);
		end
		
		$display("%t testing bitmask zero or", $time);
		cntrl = ALU_OR;
		for (i=1; i<50; i++) begin
			A = $random(); B = 0;
			#(delay);
			assert(result == A && carry_out == 0 && overflow == 0 && negative == A[63] && zero == (A == 0));
		end
		
		/* XOR TESTING */
		$display("%t testing equal input xor", $time);
		cntrl = ALU_XOR;
		for (i=0; i<50; i++) begin
			A = $random(); B = A;
			#(delay);
			assert(result == 0 && carry_out == 0 && overflow == 0 && negative == 0 && zero == 1);
		end
		
		$display("%t testing opposite input xor", $time);
		cntrl = ALU_XOR;
		for (i=0; i<50; i++) begin
			A = $random(); B = ~A;
			#(delay);
			assert(result == 64'hFFFFFFFFFFFFFFFF && carry_out == 0 && overflow == 0 && negative == 1 && zero == 0);
		end
		
		$display("%t testing zero-zero xor", $time);
		cntrl = ALU_XOR;
		A = 0; B = 0;
		#(delay);
		assert(result == 0 && carry_out == 0 && overflow == 0 && negative == 0 && zero == 1);
		
		$display("%t testing bitmask xor", $time);
		cntrl = ALU_XOR;
		for (i=0; i<50; i++) begin
			A = 64'h00000000000000FF; B = $random();
			#(delay);
			assert(result == ({B[63:8], ~B[7:0]}) && carry_out == 0 && overflow == 0 && negative == B[63] 
																											&& zero == ({B[63:8], ~B[7:0]} == 0));
		end
		
		$display("%t testing bitmask xor", $time);
		cntrl = ALU_XOR;
		for (i=0; i<50; i++) begin
			A = 0; B = $random();
			#(delay);
			assert(result == B && carry_out == 0 && overflow == 0 && negative == B[63] && zero == (B == 0));
		end
		
		/* INVALID TESTING */
		$display("%t testing 001", $time);
		cntrl = 3'b001;
		for (i=0; i<50; i++) begin
			A = $random(); B = $random();
			#(delay);
			assert(result == 0 && carry_out == 0 && overflow == 0 && negative == 0 && zero == 1);
		end
		
		$display("%t testing 111", $time);
		cntrl = 3'b111;
		for (i=0; i<50; i++) begin
			A = $random(); B = $random();
			#(delay);
			assert(result == 0 && carry_out == 0 && overflow == 0 && negative == 0 && zero == 1);
		end
	end
endmodule
