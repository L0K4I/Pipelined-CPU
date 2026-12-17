module control (op, Db, Reg2Loc, Uncondbranch, BranchBLT, BranchCBZ, MemRead, MemToReg, ALUOp, MemWrite, 
									ALUSrc, RegWrite, ImmSrc, SetFlags, Link, BrReg, IF_Flush);
	input logic [10:0] op;
	input logic [63:0] Db;
	output logic Reg2Loc, Uncondbranch, BranchBLT, BranchCBZ, MemRead, MemToReg, MemWrite, ALUSrc, RegWrite, ImmSrc, 
						SetFlags, Link, BrReg, IF_Flush;
	output logic [2:0] ALUOp;
	parameter ALU_PASS_B=3'b000, ALU_ADD=3'b010, ALU_SUBTRACT=3'b011, ALU_AND=3'b100, ALU_OR=3'b101, ALU_XOR=3'b110;
	
	assign IF_Flush = (Db == 64'b0) && BranchCBZ;
	
	always_comb begin
		if (op[10:5] == 6'b000101) begin // B
			Reg2Loc = 1'bx;
			Uncondbranch = 1'b1; 
			BranchBLT = 1'b0;
			BranchCBZ = 1'b0;
			MemRead = 1'bx;  
			MemToReg = 1'bx; 
			ALUOp = ALU_ADD; 
			MemWrite = 1'b0; 
			ALUSrc = 1'bx;  
			RegWrite = 1'b0; 
			ImmSrc = 1'bx; 
			SetFlags = 1'b0;
			Link = 1'b0;
			BrReg = 1'b0;
		end else if (op[10:5] == 6'b100101) begin // BL
			Reg2Loc = 1'bx; 
			Uncondbranch = 1'b1; 
			BranchBLT = 1'b0;
			BranchCBZ = 1'b0; 
			MemRead = 1'bx;
			MemToReg = 1'bx;
			ALUOp = ALU_ADD;
			MemWrite = 1'b0; 
			ALUSrc = 1'b0; 
			RegWrite = 1'b1;
			ImmSrc = 1'bx;
			SetFlags = 1'b0;
			Link = 1'b1;
			BrReg = 1'b0;
		end else if (op[10:3] == 8'b01010100) begin // B.LT
			Reg2Loc = 1'bx;
			Uncondbranch = 1'b0;
			BranchBLT = 1'b1;
			BranchCBZ = 1'b0; 
			MemRead = 1'bx;
			MemToReg = 1'bx;
			ALUOp = 3'bx;
			MemWrite = 1'b0; 
			ALUSrc = 1'bx;
			RegWrite = 1'b0; 
			ImmSrc = 1'bx;
			SetFlags = 1'b0;
			Link = 1'b0;
			BrReg = 1'b0;
		end else if (op[10:3] == 8'b10110100) begin // CBZ
			Reg2Loc = 1'b0; 
			Uncondbranch = 1'b0;
			BranchBLT = 1'b0;
			BranchCBZ = 1'b1;
			MemRead = 1'bx;
			MemToReg = 1'bx;
			ALUOp = ALU_PASS_B;
			MemWrite = 1'b0;
			ALUSrc = 1'b0; 
			RegWrite = 1'b0;
			ImmSrc = 1'bx;
			SetFlags = 1'b0;
			Link = 1'b0;
			BrReg = 1'b0;
		end else if (op[10:1] == 10'b1001000100) begin // ADDI
			Reg2Loc = 1'bx;
			Uncondbranch = 1'b0;
			BranchBLT = 1'b0;
			BranchCBZ = 1'b0;
			MemRead = 1'bx;
			MemToReg = 1'b0;
			ALUOp = ALU_ADD;
			MemWrite = 1'b0; 
			ALUSrc = 1'b1; 
			RegWrite = 1'b1;
			ImmSrc = 1'b1; 
			SetFlags = 1'b0;
			Link = 1'b0;
			BrReg = 1'b0;
		end else if (op[10:0] == 11'b10101011000) begin // ADDS
			Reg2Loc = 1'b1;
			Uncondbranch = 1'b0;
			BranchBLT = 1'b0;
			BranchCBZ = 1'b0;
			MemRead = 1'bx;
			MemToReg = 1'b0; 
			ALUOp = ALU_ADD;
			MemWrite = 1'b0; 
			ALUSrc = 1'b0; 
			RegWrite = 1'b1;
			ImmSrc = 1'bx;
			SetFlags = 1'b1;
			Link = 1'b0;
			BrReg = 1'b0;
		end else if (op[10:0] == 11'b11010110000) begin // BR
			Reg2Loc = 1'b0;
			Uncondbranch = 1'bx; 
			BranchBLT = 1'b0;
			BranchCBZ = 1'b0;
			MemRead = 1'bx;
			MemToReg = 1'bx;
			ALUOp = 3'bx;
			MemWrite = 1'b0; 
			ALUSrc = 1'b0; 
			RegWrite = 1'b0;
			ImmSrc = 1'bx;
			SetFlags = 1'b0;
			Link = 1'b0;
			BrReg = 1'b1;
		end else if (op[10:0] == 11'b11111000010) begin // LDUR
			Reg2Loc = 1'bx;
			Uncondbranch = 1'b0; 
			BranchBLT = 1'b0;
			BranchCBZ = 1'b0;
			MemRead = 1'b1; 
			MemToReg = 1'b1; 
			ALUOp = ALU_ADD; 
			MemWrite = 1'b0; 
			ALUSrc = 1'b1; 
			RegWrite = 1'b1;
			ImmSrc = 1'b0; 
			SetFlags = 1'b0;
			Link = 1'b0;
			BrReg = 1'b0;
		end else if (op[10:0] == 11'b11111000000) begin // STUR
			Reg2Loc = 1'b0;
			Uncondbranch = 1'b0; 
			BranchBLT = 1'b0;
			BranchCBZ = 1'b0;
			MemRead = 1'b0; 
			MemToReg = 1'bx;
			ALUOp = ALU_ADD; 
			MemWrite = 1'b1; 
			ALUSrc = 1'b1; 
			RegWrite = 1'b0;
			ImmSrc = 1'b0; 
			SetFlags = 1'b0;
			Link = 1'b0;
			BrReg = 1'b0;
		end else if (op[10:0] == 11'b11101011000) begin // SUBS
			Reg2Loc = 1'b1;
			Uncondbranch = 1'b0; 
			BranchBLT = 1'b0;
			BranchCBZ = 1'b0;
			MemRead = 1'bx;
			MemToReg = 1'b0;
			ALUOp = ALU_SUBTRACT; 
			MemWrite = 1'b0; 
			ALUSrc = 1'b0; 
			RegWrite = 1'b1;
			ImmSrc = 1'b0;
			SetFlags = 1'b1;
			Link = 1'b0;
			BrReg = 1'b0;
		end else begin // nop
			Reg2Loc = 1'b0; 
			Uncondbranch = 1'b0; 
			BranchBLT = 1'b0;
			BranchCBZ = 1'b0;
			MemRead = 1'b0; 
			MemToReg = 1'b0; 
			ALUOp = ALU_ADD;
			MemWrite = 1'b0; 
			ALUSrc = 1'b0; 
			RegWrite = 1'b0;
			ImmSrc = 1'b0;
			SetFlags = 1'b0;
			Link = 1'b0;
			BrReg = 1'b0;
		end
	end // always_comb
endmodule // control

module control_testbench();
	logic clk;
	logic [10:0] op;
	logic [63:0] Db;
	logic Reg2Loc, Uncondbranch, BranchBLT, BranchCBZ, MemRead, MemToReg, MemWrite, ALUSrc, RegWrite, ImmSrc, SetFlags, Link, BrReg, IF_Flush;
	logic [2:0] ALUOp;
	control dut (.*);

	// simulate virtual clock
	parameter CLOCK_PERIOD=100;
	initial begin
	  clk <= 0;
	  forever #(CLOCK_PERIOD/2) clk <= ~clk; // forever toggle the clock
	end // initial
	
	initial begin
		op <= 6'b000101; @(posedge clk); // B
		op <= 7'b0001011; @(posedge clk); // B w/range
		op <= 6'b100101; @(posedge clk); // BL
		op <= 7'b1001011; @(posedge clk); // BL w/range
		op <= 8'b01010100; @(posedge clk); // B.LT
		op <= 9'b010101001; @(posedge clk); // B.LT w/range
		op <= 8'b10110100; @(posedge clk); // CBZ
		op <= 9'b101101001; @(posedge clk); // CBZ w/range
		op <= 10'b1001000100; @(posedge clk); // ADDI	
		op <= 11'b10010001001; @(posedge clk); // ADDI w/range
		op <= 11'b10101011000; @(posedge clk); // ADDS
		op <= 11'b11010110000; @(posedge clk);	// BR
		op <= 11'b11111000010; @(posedge clk);	// LDUR
		op <= 11'b11111000000; @(posedge clk); // STUR
		op <= 11'b11101011000; @(posedge clk); // SUBS
		op <= 11'b11111111000; @(posedge clk); // nop
		@(posedge clk);
		$stop;
	end // initial
endmodule // control_testbench
