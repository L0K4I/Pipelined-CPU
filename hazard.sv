`timescale 1ps/1ps
module hazard (IE_MemRead, IE_Rd, II_Rn, II_Rm, II_Rd, II_BR, PCWrite, IFIDWrite, ControlZero);
	input logic [4:0] IE_Rd, II_Rn, II_Rm, II_Rd;
	input logic IE_MemRead, II_BR;
	output logic PCWrite, IFIDWrite, ControlZero;
	
	always_comb begin
		if (IE_MemRead && (IE_Rd == II_Rn || IE_Rd == II_Rm || (IE_Rd == II_Rd && II_BR))) begin
			PCWrite = 0;
			IFIDWrite = 0; 
			ControlZero = 0;
		end else begin
			PCWrite = 1;
			IFIDWrite = 1; 
			ControlZero = 1;
		end
	end // always_comb
	
endmodule // forward

module hazard_testbench();
	logic [4:0] IE_Rd, II_Rn, II_Rm, II_Rd;
	logic IE_MemRead, II_BR;
	logic PCWrite, IFIDWrite, ControlZero;
	hazard dut (.*);
	
	parameter delay = 500;
	initial $timeformat(-9, 2, " ns", 10);
	
	integer i;
	initial begin
		$display("%t testing read = 0", $time);
		IE_MemRead = 0; IE_Rd = 5'd1; II_Rn = 5'd1; II_Rm = 5'd0;
		#(delay);
		assert(PCWrite == 1 && IFIDWrite == 1 && ControlZero == 1); 
		
		IE_MemRead = 0; IE_Rd = 5'd1; II_Rn = 5'd0; II_Rm = 5'd1;
		#(delay);
		assert(PCWrite == 1 && IFIDWrite == 1 && ControlZero == 1); 
		
		IE_MemRead = 0; IE_Rd = 5'd0; II_Rn = 5'd1; II_Rm = 5'd2;
		#(delay);
		assert(PCWrite == 1 && IFIDWrite == 1 && ControlZero == 1); 
		
		$display("%t testing read = 1", $time);
		IE_MemRead = 1; IE_Rd = 5'd1; II_Rn = 5'd1; II_Rm = 5'd0;
		#(delay);
		assert(PCWrite == 0 && IFIDWrite == 0 && ControlZero == 0); 
		
		IE_MemRead = 1; IE_Rd = 5'd1; II_Rn = 5'd0; II_Rm = 5'd1;
		#(delay);
		assert(PCWrite == 0 && IFIDWrite == 0 && ControlZero == 0); 
		
		IE_MemRead = 1; IE_Rd = 5'd1; II_Rn = 5'd1; II_Rm = 5'd1;
		#(delay);
		assert(PCWrite == 0 && IFIDWrite == 0 && ControlZero == 0); 
		
	end // initial
endmodule // hazard_testbench
