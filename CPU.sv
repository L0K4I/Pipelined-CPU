`timescale 1ps/1ps 
module CPU (clk, reset);
	input logic clk, reset;
	logic Reg2Loc, Uncondbranch, BranchBLT, BranchCBZ, MemRead, MemToReg, MemWrite, ALUSrc, RegWrite, ImmSrc, SetFlags, Link, BrReg, IF_Flush;
	logic PCSrc, PCWrite, IFIDWrite, ControlZero, notControlZero, PCSrc_En, PCSrc_Flush, IFID3reset;
	logic [2:0] ALUOp;

	parameter ALU_PASS_B=3'b000, ALU_ADD=3'b010, ALU_SUBTRACT=3'b011, ALU_AND=3'b100, ALU_OR=3'b101, ALU_XOR=3'b110;

	logic [63:0] PC, PC_next, UBr0, UBr1, Br0, Br1, UncondUnshifted, UncondShifted, BrReg0;
	logic [31:0] instruction;
	logic [18:0] CondAddr19;
	logic [25:0] BrAddr26; // uncondB chooses CB vs B, branch chooses uncondB vs PC+4, BrReg chooses branch vs register
	logic [8:0] DAddr9;
	logic [11:0] Imm12;
	logic orbranch, BrTaken, CondBr, FlagBLT, BrCBZ, BrBLT;
	
	logic [63:0] Da, Db, Da0, Db0, ALUSrc1, ImmSrc0, ImmSrc1, AluB, ALUOut, aluFwdA, aluFwdB;
	logic [4:0] Rm, Rn, Rd, Rb, Rd_raw; // Rb for BR op, Rd_raw for BL op
	
	logic negative, zero, overflow, carry_out;
	logic negativeFlag, zeroFlag, overflowFlag, carry_outFlag;
	logic n_din, z_din, o_din, c_din;
	
	logic [63:0] MemOut, RegNext, RegNext0;
	
	logic [1:0] FwdA, FwdB;
	logic FwdReadA, FwdReadB;
	
	// Pipelined Registers
	logic IDEX_Uncondbranch, IDEX_BranchBLT, IDEX_BranchCBZ, IDEX_MemRead, IDEX_MemToReg, IDEX_MemWrite, IDEX_ALUSrc, 
									IDEX_RegWrite, IDEX_ImmSrc, IDEX_SetFlags, IDEX_Link, IDEX_BrReg;
	logic [2:0] IDEX_ALUOp;
	logic EXMEM_Uncondbranch, EXMEM_BranchBLT, EXMEM_BranchCBZ, EXMEM_MemRead, EXMEM_MemToReg, EXMEM_MemWrite, EXMEM_RegWrite, EXMEM_Link, EXMEM_BrReg; 
	logic MEMWB_MemToReg, MEMWB_RegWrite, MEMWB_BrReg, MEMWB_Link;
	
	logic [63:0] IFID_PC, IFID_PC4;
	logic [31:0] IFID_Instruction;
	logic [63:0] IDEX_PC, IDEX_PC4, IDEX_Da, IDEX_Db, IDEX_ImmSrc0, IDEX_ImmSrc1, IDEX_UBr0, IDEX_UBr1, IDEX_Br1;
	logic [4:0] IDEX_Rd_raw, IDEX_Rm, IDEX_Rn, IDEX_Rd;
	logic [63:0] EXMEM_PC4, EXMEM_Br1, EXMEM_ALUOut, EXMEM_Db, EXMEM_FwdB;
	logic [4:0] EXMEM_Rd_raw, EXMEM_Rd;
	logic EXMEM_zero;
	logic [63:0] MEMWB_PC4, MEMWB_MemOut, MEMWB_ALUOut;
	logic [4:0] MEMWB_Rd_raw, MEMWB_Rd;

	/* Pipelined CPU Stages */
	// IF
	instructmem inst (.address(PC), .instruction, .clk);
	D_FFx64 PCReg (.clk, .reset, .enable(PCWrite), .D(PC_next), .Q(PC));
	mux64x2x1 brTaken (.in({EXMEM_Br1, Br0}), .sel(PCSrc), .out(BrReg0)); // (0: PC + 4, 1: Shift2 + PC {Branch-Type})
	mux64x2x1 brReg (.in({EXMEM_FwdB, BrReg0}), .sel(EXMEM_BrReg), .out(PC_next)); // (0: defualt, 1: R(Rt) {BR command})
	alu adder4 (.A(PC), .B(64'd4), .cntrl(ALU_ADD), .result(Br0), .negative(), .zero(), .overflow(), .carry_out());

	// IFID Regs
	or #50 pcif (PCSrc_Flush, PCSrc, IF_Flush, Uncondbranch);
	or #50 IFID3resetor (IFID3reset, PCSrc_Flush, reset);
	D_FFx64 IFID1 (.clk, .reset, .enable(IFIDWrite), .D(PC), .Q(IFID_PC)); // stall
	D_FFx64 IFID2 (.clk, .reset, .enable(IFIDWrite), .D(Br0), .Q(IFID_PC4)); // stall
	D_FFx32 IFID3 (.clk, .reset(IFID3reset), .enable(IFIDWrite), .D(instruction), .Q(IFID_Instruction)); 
	
	// ID
	hazard hazardunit (.IE_MemRead(IDEX_MemRead), .IE_Rd(IDEX_Rd), .II_Rn(Rn), .II_Rm(Rb), .II_Rd(Rd), .II_BR(BrReg),
																.PCWrite, .IFIDWrite, .ControlZero);
	
	assign CondAddr19 = IFID_Instruction[23:5];
	assign BrAddr26 = IFID_Instruction[25:0];
	assign DAddr9 = IFID_Instruction[20:12];
	assign Imm12 = IFID_Instruction[21:10];
	assign Rm = IFID_Instruction[20:16];
	assign Rn = IFID_Instruction[9:5];
	assign Rd_raw = IFID_Instruction[4:0];
	
	control ctrl (.op(IFID_Instruction[31:21]), .Db, .Reg2Loc, .Uncondbranch, .BranchBLT, .BranchCBZ, .MemRead, 
										.MemToReg, .ALUOp, .MemWrite, .ALUSrc, .RegWrite, .ImmSrc, .SetFlags, .Link, .BrReg, .IF_Flush);
	
	mux5x2x1 alureg2 (.in({Rm, Rd_raw}), .sel(Reg2Loc), .out(Rb));
	mux5x2x1 alurd (.in({5'd30, Rd_raw}), .sel(Link), .out(Rd));
	regfile regs (.ReadRegister1(Rn), .ReadRegister2(Rb), .WriteRegister(MEMWB_Rd), .RegWrite(MEMWB_RegWrite), // unsure if Rd or MEM_Rd
						.ReadData1(Da0), .ReadData2(Db0), .WriteData(RegNext), .clk);
	mux64x2x1 fwdreadA (.in({RegNext, Da0}), .sel(FwdReadA), .out(Da)); // Da/Db0 are basic reads, Da/Db1 are from write during read
	mux64x2x1 fwdreadB (.in({RegNext, Db0}), .sel(FwdReadB), .out(Db));
	signextend #(.BITCOUNT(9)) SE9 (.in(DAddr9), .out(ImmSrc0)); // D-type imm
	zeroextend #(.BITCOUNT(12)) ZE12 (.in(Imm12), .out(ImmSrc1)); // I-type imm
	signextend #(.BITCOUNT(19)) SE19 (.in(CondAddr19), .out(UBr0)); // CB-type shift
	signextend #(.BITCOUNT(26)) SE26 (.in(BrAddr26), .out(UBr1)); // B-type shift
	
	mux64x2x1 uncondB (.in({UBr1, UBr0}), .sel(Uncondbranch), .out(UncondUnshifted)); // (0: CB immediate, 1: B immediate)
	lsl2 shifter (.in(UncondUnshifted), .out(UncondShifted));
	alu adderuncond (.A(UncondShifted), .B(IFID_PC), .cntrl(ALU_ADD), .result(Br1), .negative(), .zero(), .overflow(), .carry_out());
	
	// IDEX Regs
	not #50 notCZ (notControlZero, ControlZero);
	or #50 pcen (PCSrc_En, PCSrc, reset, notControlZero);
	D_FF IDEXwb1 (.clk, .reset(PCSrc_En), .d(MemToReg), .q(IDEX_MemToReg));
	D_FF IDEXwb2 (.clk, .reset(PCSrc_En), .d(RegWrite), .q(IDEX_RegWrite));
	D_FF IDEXwb3 (.clk, .reset(PCSrc_En), .d(BrReg), .q(IDEX_BrReg));	
	D_FF IDEXwb4 (.clk, .reset(PCSrc_En), .d(Link), .q(IDEX_Link));	
	D_FF IDEXm1 (.clk, .reset(PCSrc_En), .d(Uncondbranch), .q(IDEX_Uncondbranch));
	D_FF IDEXm2 (.clk, .reset(PCSrc_En), .d(BranchBLT), .q(IDEX_BranchBLT));
	D_FF IDEXm3 (.clk, .reset(PCSrc_En), .d(BranchCBZ), .q(IDEX_BranchCBZ));
	D_FF IDEXm4 (.clk, .reset(PCSrc_En), .d(MemRead), .q(IDEX_MemRead));
	D_FF IDEXm5 (.clk, .reset(PCSrc_En), .d(MemWrite), .q(IDEX_MemWrite));
	D_FF IDEXex1 (.clk, .reset(PCSrc_En), .d(ALUSrc), .q(IDEX_ALUSrc));
	D_FF IDEXex2 (.clk, .reset(PCSrc_En), .d(ImmSrc), .q(IDEX_ImmSrc));
	D_FF IDEXex3 (.clk, .reset(PCSrc_En), .d(SetFlags), .q(IDEX_SetFlags));
	D_FF IDEXex4a (.clk, .reset(PCSrc_En), .d(ALUOp[2]), .q(IDEX_ALUOp[2]));
	D_FF IDEXex4b (.clk, .reset(PCSrc_En), .d(ALUOp[1]), .q(IDEX_ALUOp[1]));
	D_FF IDEXex4c (.clk, .reset(PCSrc_En), .d(ALUOp[0]), .q(IDEX_ALUOp[0]));
	
	D_FFx64 IDEX1 (.clk, .reset, .enable(1'b1), .D(IFID_PC), .Q(IDEX_PC));
	D_FFx64 IDEXD2 (.clk, .reset, .enable(1'b1), .D(IFID_PC4), .Q(IDEX_PC4));
	D_FFx64 IDEX3 (.clk, .reset, .enable(1'b1), .D(Da), .Q(IDEX_Da));
	D_FFx64 IDEX4 (.clk, .reset, .enable(1'b1), .D(Db), .Q(IDEX_Db));
	D_FFx64 IDEX5 (.clk, .reset, .enable(1'b1), .D(ImmSrc0), .Q(IDEX_ImmSrc0));
	D_FFx64 IDEX6 (.clk, .reset, .enable(1'b1), .D(ImmSrc1), .Q(IDEX_ImmSrc1));
	D_FFx64 IDEX7 (.clk, .reset, .enable(1'b1), .D(UBr0), .Q(IDEX_UBr0));
	D_FFx64 IDEX8 (.clk, .reset, .enable(1'b1), .D(UBr1), .Q(IDEX_UBr1));
	D_FFx5  IDEX9 (.clk, .reset, .enable(1'b1), .D(Rd_raw), .Q(IDEX_Rd_raw));
	D_FFx5 IDEX10 (.clk, .reset, .enable(1'b1), .D(Rn), .Q(IDEX_Rn));
	D_FFx5 IDEX11 (.clk, .reset, .enable(1'b1), .D(Rb), .Q(IDEX_Rm));
	D_FFx5 IDEX12 (.clk, .reset, .enable(1'b1), .D(Rd), .Q(IDEX_Rd));
	D_FFx64 IDEX13 (.clk, .reset, .enable(1'b1), .D(Br1), .Q(IDEX_Br1));
	
	// EX
	logic [3:0][63:0] fwdAMux_in, fwdBMux_in;
	mux64x2x1 immsrc (.in({IDEX_ImmSrc1, IDEX_ImmSrc0}), .sel(IDEX_ImmSrc), .out(ALUSrc1)); // select between using imm or regb
	
	forward fwd (.IE_Rn(IDEX_Rn), .IE_Rm(IDEX_Rm), .EM_RegWrite(EXMEM_RegWrite), .EM_Rd(EXMEM_Rd), .II_Rn(Rn), .II_Rm(Rb),
											.MW_RegWrite(MEMWB_RegWrite), .MW_Rd(MEMWB_Rd), .FwdA, .FwdB, .FwdReadA, .FwdReadB);
//	mux64x2x1 alusrc (.in({ALUSrc1, IDEX_Db}), .sel(IDEX_ALUSrc), .out(AluB)); // imm vs normal
	assign fwdAMux_in[3] = 64'dx; // cannot use basic concatenation for 4x1 muxes
	assign fwdAMux_in[2] = EXMEM_ALUOut;
	assign fwdAMux_in[1] = RegNext;
	assign fwdAMux_in[0] = IDEX_Da;
	assign fwdBMux_in[3] = 64'dx;
	assign fwdBMux_in[2] = EXMEM_ALUOut;
	assign fwdBMux_in[1] = RegNext;
	assign fwdBMux_in[0] = IDEX_Db; 
	mux64x4x1 ForwardA (.in(fwdAMux_in), .sel(FwdA), .out(aluFwdA));
	mux64x4x1 ForwardB (.in(fwdBMux_in), .sel(FwdB), .out(AluB));
	mux64x2x1 alusrc (.in({ALUSrc1, AluB}), .sel(IDEX_ALUSrc), .out(aluFwdB));
	
	alu adderalu (.A(aluFwdA), .B(aluFwdB), .cntrl(IDEX_ALUOp), .result(ALUOut), .negative, .zero, .overflow, .carry_out);
	
	mux2x1 nflagload (.in({negative, negativeFlag}), .sel(IDEX_SetFlags), .out(n_din));
	mux2x1 zflagload (.in({zero, zeroFlag}), .sel(IDEX_SetFlags), .out(z_din));
	mux2x1 oflagload (.in({overflow, overflowFlag}), .sel(IDEX_SetFlags), .out(o_din));
	mux2x1 cflagload (.in({carry_out, carry_outFlag}), .sel(IDEX_SetFlags), .out(c_din));
	
	// EXMEM Regs
	D_FF EXMEMwb1 (.clk, .reset, .d(IDEX_MemToReg), .q(EXMEM_MemToReg));
	D_FF EXMEMwb2 (.clk, .reset, .d(IDEX_RegWrite), .q(EXMEM_RegWrite));
	D_FF EXMEMwb3 (.clk, .reset, .d(IDEX_BrReg), .q(EXMEM_BrReg));
	D_FF EXMEMwb4 (.clk, .reset, .d(IDEX_Link), .q(EXMEM_Link));
	D_FF EXMEMm1 (.clk, .reset, .d(IDEX_Uncondbranch), .q(EXMEM_Uncondbranch));
	D_FF EXMEMm2 (.clk, .reset, .d(IDEX_BranchBLT), .q(EXMEM_BranchBLT));
	D_FF EXMEMm3 (.clk, .reset, .d(IDEX_BranchCBZ), .q(EXMEM_BranchCBZ));
	D_FF EXMEMm4 (.clk, .reset, .d(IDEX_MemRead), .q(EXMEM_MemRead));
	D_FF EXMEMm5 (.clk, .reset, .d(IDEX_MemWrite), .q(EXMEM_MemWrite));

	D_FFx64 EXMEM1 (.clk, .reset, .enable(1'b1), .D(IDEX_PC4), .Q(EXMEM_PC4));
	D_FFx64 EXMEM2 (.clk, .reset, .enable(1'b1), .D(IDEX_Br1), .Q(EXMEM_Br1));
	D_FFx64 EXMEM3 (.clk, .reset, .enable(1'b1), .D(ALUOut), .Q(EXMEM_ALUOut));
	D_FFx64 EXMEM4 (.clk, .reset, .enable(1'b1), .D(IDEX_Db), .Q(EXMEM_Db));
	D_FFx64 EXMEM5 (.clk, .reset, .enable(1'b1), .D(AluB), .Q(EXMEM_FwdB));
	D_FFx5 EXMEM6 (.clk, .reset, .enable(1'b1), .D(IDEX_Rd_raw), .Q(EXMEM_Rd_raw));
	D_FFx5 EXMEM7 (.clk, .reset, .enable(1'b1), .D(IDEX_Rd), .Q(EXMEM_Rd));
	D_FF EXMEM8 (.clk, .reset, .d(zero), .q(EXMEM_zero));
	
	D_FF nReg (.d(n_din), .q(negativeFlag), .reset, .clk);
	D_FF zReg (.d(z_din), .q(zeroFlag), .reset, .clk);
	D_FF ofReg (.d(o_din), .q(overflowFlag), .reset, .clk);
	D_FF coutReg (.d(c_din), .q(carry_outFlag), .reset, .clk);
	
	// MEM
	and #50 cbzAnd (BrCBZ, EXMEM_BranchCBZ, EXMEM_zero);
	xor #50 flagXor (FlagBLT, negativeFlag, overflowFlag); 
	and #50 bltAnd (BrBLT, EXMEM_BranchBLT, FlagBLT);
	or #50 CondOr (CondBr, BrBLT, BrCBZ);
	or #50 uncondOr (PCSrc, EXMEM_Uncondbranch, CondBr, EXMEM_BrReg); // pushes directly to PC in IFID
	datamem data (.address(EXMEM_ALUOut), .write_enable(EXMEM_MemWrite), .read_enable(EXMEM_MemRead), 
						.write_data(EXMEM_FwdB), .clk, .xfer_size(4'd8), .read_data(MemOut));
	
	// MEMWB Regs
	D_FF MEMWBwb1 (.clk, .reset, .d(EXMEM_MemToReg), .q(MEMWB_MemToReg));
	D_FF MEMWBwb2 (.clk, .reset, .d(EXMEM_RegWrite), .q(MEMWB_RegWrite));
	D_FF MEMWBwb3 (.clk, .reset, .d(EXMEM_BrReg), .q(MEMWB_BrReg));
	D_FF MEMWBwb4 (.clk, .reset, .d(EXMEM_Link), .q(MEMWB_Link));
	
	D_FFx64 MEMWB1 (.clk, .reset, .enable(1'b1), .D(EXMEM_PC4), .Q(MEMWB_PC4));
	D_FFx64 MEMWB2 (.clk, .reset, .enable(1'b1), .D(MemOut), .Q(MEMWB_MemOut));
	D_FFx64 MEMWB3 (.clk, .reset, .enable(1'b1), .D(EXMEM_ALUOut), .Q(MEMWB_ALUOut));
	D_FFx5 MEMWB4 (.clk, .reset, .enable(1'b1), .D(EXMEM_Rd_raw), .Q(MEMWB_Rd_raw));
	D_FFx5 MEMWB5 (.clk, .reset, .enable(1'b1), .D(EXMEM_Rd), .Q(MEMWB_Rd));
	
	// WB
	mux64x2x1 alumem (.in({MEMWB_MemOut, MEMWB_ALUOut}), .sel(MEMWB_MemToReg), .out(RegNext0));
	mux64x2x1 alulink (.in({MEMWB_PC4, RegNext0}), .sel(MEMWB_Link), .out(RegNext));
endmodule // CPU
