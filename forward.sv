`timescale 1ps/1ps
module forward (IE_Rn, IE_Rm, EM_RegWrite, EM_Rd, II_Rn, II_Rm, MW_RegWrite, MW_Rd, FwdA, FwdB, FwdReadA, FwdReadB);
	input logic [4:0] IE_Rn, IE_Rm, EM_Rd, MW_Rd, II_Rn, II_Rm;
	input logic EM_RegWrite, MW_RegWrite;
	output logic [1:0] FwdA, FwdB;
	output logic FwdReadA, FwdReadB;
	
	assign FwdReadA = MW_RegWrite && (MW_Rd != 5'd31) && (MW_Rd == II_Rn);
	assign FwdReadB = MW_RegWrite && (MW_Rd != 5'd31) && (MW_Rd == II_Rm);

	always_comb begin
		if (EM_RegWrite && EM_Rd != 31 && EM_Rd == IE_Rn) 			FwdA = 2'b10;
		else if (MW_RegWrite && MW_Rd != 31 && MW_Rd == IE_Rn) 	FwdA = 2'b01;
		else																		FwdA = 2'b00;
		
		if (EM_RegWrite && EM_Rd != 31 && EM_Rd == IE_Rm) 			FwdB = 2'b10;
		else if (MW_RegWrite && MW_Rd != 31 && MW_Rd == IE_Rm) 	FwdB = 2'b01;
		else																		FwdB = 2'b00;
	end // always_comb
	
endmodule // forward

module forward_testbench();
	logic [4:0] IE_Rn, IE_Rm, EM_Rd, MW_Rd, II_Rn, II_Rm;
	logic EM_RegWrite, MW_RegWrite;
	logic [1:0] FwdA, FwdB;
	forward dut (.*);
	
	parameter delay = 500;
	initial $timeformat(-9, 2, " ns", 10);
	
	integer i;
	initial begin
		$display("%t testing EX Hazard A and B", $time);
		EM_RegWrite = 1; MW_RegWrite = 1; EM_Rd = 1; MW_Rd = 1; IE_Rn = 1; IE_Rm = 1;
		#(delay);
		assert((FwdA == 2'b10) && (FwdB == 2'b10)); // basic case
		
		EM_RegWrite = 1; MW_RegWrite = 0; EM_Rd = 1; MW_Rd = 1; IE_Rn = 1; IE_Rm = 1;
		#(delay);
		assert((FwdA == 2'b10) && (FwdB == 2'b10)); // fail write MEM (EX priority, no change)
		
		EM_RegWrite = 1; MW_RegWrite = 1; EM_Rd = 1; MW_Rd = 31; IE_Rn = 1; IE_Rm = 1; 
		#(delay);
		assert((FwdA == 2'b10) && (FwdB == 2'b10)); // fail 31 MEM (EX priority, no change)
		
		EM_RegWrite = 1; MW_RegWrite = 1; EM_Rd = 1; MW_Rd = 2; IE_Rn = 1; IE_Rm = 1; 
		#(delay);
		assert((FwdA == 2'b10) && (FwdB == 2'b10)); // fail equal MEM (EX priority, no change)
		
		$display("%t testing MEM Hazard A and B", $time);
		EM_RegWrite = 0; MW_RegWrite = 1; EM_Rd = 2; MW_Rd = 1; IE_Rn = 1; IE_Rm = 1; 
		#(delay);
		assert((FwdA == 2'b01) && (FwdB == 2'b01)); // basic case (full failure in EX)
		
		EM_RegWrite = 0; MW_RegWrite = 1; EM_Rd = 1; MW_Rd = 1; IE_Rn = 1; IE_Rm = 1; 
		#(delay);
		assert((FwdA == 2'b01) && (FwdB == 2'b01)); // write failure in EX
		
		EM_RegWrite = 1; MW_RegWrite = 1; EM_Rd = 31; MW_Rd = 1; IE_Rn = 1; IE_Rm = 1; 
		#(delay);
		assert((FwdA == 2'b01) && (FwdB == 2'b01)); // 31 failure in EX
		
		EM_RegWrite = 1; MW_RegWrite = 1; EM_Rd = 2; MW_Rd = 1; IE_Rn = 1; IE_Rm = 1; 
		#(delay);
		assert((FwdA == 2'b01) && (FwdB == 2'b01)); // eq failure in EX
		
		$display("%t testing no Hazard A and B", $time);
		EM_RegWrite = 0; MW_RegWrite = 0; EM_Rd = 0; MW_Rd = 0; IE_Rn = 0; IE_Rm = 0;
		#(delay);
		assert((FwdA == 2'b00) && (FwdB == 2'b00)); // basic case
		
		EM_RegWrite = 0; MW_RegWrite = 0; EM_Rd = 1; MW_Rd = 1; IE_Rn = 1; IE_Rm = 1; 
		#(delay);
		assert((FwdA == 2'b00) && (FwdB == 2'b00)); // fail writes
		
		EM_RegWrite = 0; MW_RegWrite = 0; EM_Rd = 31; MW_Rd = 31; IE_Rn = 1; IE_Rm = 1; 
		#(delay);
		assert((FwdA == 2'b00) && (FwdB == 2'b00)); // fail 31
		
		EM_RegWrite = 0; MW_RegWrite = 0; EM_Rd = 1; MW_Rd = 1; IE_Rn = 1; IE_Rm = 1;
		#(delay);
		assert((FwdA == 2'b00) && (FwdB == 2'b00)); // fail eq
	end // initial
endmodule // forward_testbench
