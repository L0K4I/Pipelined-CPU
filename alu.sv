/* Meaning of signals in and out of the ALU:

	Flags:
	negative: whether the result output is negative if interpreted as 2's comp.
	zero: whether the result output was a 64-bit zero.
	overflow: on an add or subtract, whether the computation overflowed if the inputs are interpreted as 2's comp.
	carry_out: on an add or subtract, whether the computation produced a carry-out.

	cntrl			Operation						Notes:
	000:			result = B						value of overflow and carry_out unimportant
	010:			result = A + B
	011:			result = A - B
	100:			result = bitwise A & B		value of overflow and carry_out unimportant
	101:			result = bitwise A | B		value of overflow and carry_out unimportant
	110:			result = bitwise A XOR B	value of overflow and carry_out unimportant
*/
`timescale 1ps/1ps
module alu (A, B, cntrl, result, negative, zero, overflow, carry_out);
	input logic [63:0] A, B;
	input logic [2:0] cntrl;
	output logic [63:0] result;
	output logic negative, zero, overflow, carry_out;
	
	logic  [63:0] b_neg, ab_b, ab_add, ab_sub, ab_and, ab_or, ab_xor;
	logic  [63:1] zero_test, C_out_prev_neg, C_out_prev_add, C_out_prev_sub;
	logic  [62:1] not_b;
	logic  not_b0, not_b63, C_out_add, C_out_sub, carry_out_62, not_zero;
	
	assign ab_b = B;
	assign negative = result[63];

	// negative b for idx0
	not #50 notb0 (not_b0, B[0]);
	full_adder neg0 (.A(not_b0), .B('1), .C_in('0), .C_out(C_out_prev_neg[1]), .sum(b_neg[0]));
	
	
	// negative b for idx63
	not #50 notb63 (not_b63, B[63]);
	full_adder neg63 (.A(not_b63), .B('0), .C_in(C_out_prev_neg[63]), .C_out(), .sum(b_neg[63]));
	
	// functions for idx0
	full_adder add0 (.A(A[0]), .B(B[0]), .C_in('0), .C_out(C_out_prev_add[1]), .sum(ab_add[0]));
	full_adder sub0 (.A(A[0]), .B(b_neg[0]), .C_in('0), .C_out(C_out_prev_sub[1]), .sum(ab_sub[0]));
	and #50 andab0 (ab_and[0], A[0], B[0]);
	or #50 andor0 (ab_or[0], A[0], B[0]);
	xor #50 andxor0 (ab_xor[0], A[0], B[0]);
	mux8x1 bitmux0 (.in({'0, ab_xor[0], ab_or[0], ab_and[0], ab_sub[0], ab_add[0], '0, ab_b[0]}), .sel(cntrl), .out(result[0]));
	
	// functions for idx62
	full_adder add62 (.A(A[62]), .B(B[62]), .C_in(C_out_prev_add[62]), .C_out(C_out_prev_add[63]), .sum(ab_add[62]));
	full_adder sub62 (.A(A[62]), .B(b_neg[62]), .C_in(C_out_prev_sub[62]), .C_out(C_out_prev_sub[63]), .sum(ab_sub[62]));
	and #50 andab62 (ab_and[62], A[62], B[62]);
	or #50 andor62 (ab_or[62], A[62], B[62]);
	xor #50 andxor62 (ab_xor[62], A[62], B[62]);
	mux8x1 bitmux62 (.in({'0, ab_xor[62], ab_or[62], ab_and[62], ab_sub[62], ab_add[62], '0, ab_b[62]}), .sel(cntrl), .out(result[62]));
	
	// functions for idx63
	full_adder add63 (.A(A[63]), .B(B[63]), .C_in(C_out_prev_add[63]), .C_out(C_out_add), .sum(ab_add[63]));
	full_adder sub63 (.A(A[63]), .B(b_neg[63]), .C_in(C_out_prev_sub[63]), .C_out(C_out_sub), .sum(ab_sub[63]));
	and #50 andab63 (ab_and[63], A[63], B[63]);
	or #50 andor63 (ab_or[63], A[63], B[63]);
	xor #50 andxor63 (ab_xor[63], A[63], B[63]);
	mux8x1 bitmux63 (.in({'0, ab_xor[63], ab_or[63], ab_and[63], ab_sub[63], ab_add[63], '0, ab_b[63]}), .sel(cntrl), .out(result[63]));
	
	// carryout 
	mux8x1 bitmux62cout (.in({'0, '0, '0, '0, C_out_prev_sub[63], C_out_prev_add[63], '0, '0}), .sel(cntrl), .out(carry_out_62));
	mux8x1 bitmux63cout (.in({'0, '0, '0, '0, C_out_sub, C_out_add, '0, '0}), .sel(cntrl), .out(carry_out)); 
	
	// overflow flag
	xor #50 xoroverflow (overflow, carry_out_62, carry_out);	

	genvar bit_idx;
	generate
		// negative b for all idx
		for (bit_idx = 1; bit_idx < 63; bit_idx++) begin : negative_b
			not #50 notb (not_b[bit_idx], B[bit_idx]);
			full_adder neg (.A(not_b[bit_idx]), .B('0), .C_in(C_out_prev_neg[bit_idx]), 
																	.C_out(C_out_prev_neg[bit_idx + 1]), .sum(b_neg[bit_idx]));
		end // for bit_idx
		
		
		// functions for most idx
		for (bit_idx = 1; bit_idx < 62; bit_idx++) begin : mux_AB
			full_adder add (.A(A[bit_idx]), .B(B[bit_idx]), .C_in(C_out_prev_add[bit_idx]), 
																			.C_out(C_out_prev_add[bit_idx + 1]), .sum(ab_add[bit_idx]));
			full_adder sub (.A(A[bit_idx]), .B(b_neg[bit_idx]), .C_in(C_out_prev_sub[bit_idx]), 
																			.C_out(C_out_prev_sub[bit_idx + 1]), .sum(ab_sub[bit_idx]));
																			
			and #50 andab (ab_and[bit_idx], A[bit_idx], B[bit_idx]);
			or #50 andor (ab_or[bit_idx], A[bit_idx], B[bit_idx]);
			xor #50 andxor (ab_xor[bit_idx], A[bit_idx], B[bit_idx]);
			
			mux8x1 bitmux (.in({'0, ab_xor[bit_idx], ab_or[bit_idx], ab_and[bit_idx], ab_sub[bit_idx], 
											ab_add[bit_idx], '0, ab_b[bit_idx]}), .sel(cntrl), .out(result[bit_idx]));
		end // for bit_idx
		
		// compute zero flag (special cases for idx0 and idx63)
		or #50 orzero0 (zero_test[1], result[0], '0);
		for (bit_idx = 1; bit_idx < 63; bit_idx++) begin : zero_flag
			or #50 orzero (zero_test[bit_idx + 1], result[bit_idx], zero_test[bit_idx]);
		end // for bit_idx
		or #50 orzero63 (not_zero, result[63], zero_test[63]);
		not #50 notzero (zero, not_zero);
	endgenerate 
endmodule // alu

