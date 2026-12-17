/**
	regfile takes 1-bit clk and RegWrite, 5-bit ReadRegister1, ReadRegister2 and WriteRegister, and 64-bit
	WriteData as inputs. It returns 64-bit ReadData1 and ReadData2. 
	clk acts as a system clock. RegWrite is an enable signal to write new data into a register.
	ReadRegister1 and ReadRegister2 denote addresses of registers to asynchronously read from, and 
	ReadData1 and ReadData2 are the contents of the addresses specified by ReadRegister1 and ReadRegister2.
	WriteRegister denotes the address to write new data, and Writedata is the data to write at that address.
	This module serves to act as the register file for our system.
*/
`timescale 1ps/1ps 
module regfile (ReadData1, ReadData2, WriteData, ReadRegister1, ReadRegister2, WriteRegister, RegWrite, clk);
	input logic clk, RegWrite;
	input logic [4:0] ReadRegister1, ReadRegister2, WriteRegister;
	input logic [63:0] WriteData;
	output logic [63:0] ReadData1, ReadData2;
	logic  [31:0][63:0] reg_outs; 
	logic  [31:0] select_write;
	
	decoder5x32 decoder (.enable(RegWrite), .in(WriteRegister), .out(select_write));
	
	genvar reg_addr;
	generate
		for (reg_addr = 0; reg_addr < 31; reg_addr++) begin : instantiate_regs
			D_FFx64 register (.clk, .reset('0), .enable(select_write[reg_addr]), .D(WriteData), .Q(reg_outs[reg_addr]));
		end // for reg_addr
	endgenerate
	D_FFx64 zero_reg (.clk, .reset('1), .enable('0), .D('0), .Q(reg_outs[31]));
	
	mux64x32x1 read1 (.in(reg_outs), .sel(ReadRegister1), .out(ReadData1));
	mux64x32x1 read2 (.in(reg_outs), .sel(ReadRegister2), .out(ReadData2));
endmodule // regfile

module regfile_testbench();
	logic clk, RegWrite;
	logic [4:0] ReadRegister1, ReadRegister2, WriteRegister;
	logic [63:0] WriteData;
	logic [63:0] ReadData1, ReadData2;
	regfile dut (.*);
	
	// simulate virtual clock
	parameter CLOCK_PERIOD=1000; // longer clock!
	initial begin
	  clk <= 0;
	  forever #(CLOCK_PERIOD/2) clk <= ~clk; // forever toggle the clock
	end // initial
	
	initial begin 
		WriteData <= 567; ReadRegister1 <= 0; ReadRegister2 <= 1; 
		WriteRegister <= 0; RegWrite <= 1; @(posedge clk); // write 567 to 0
		
		WriteData <= 99; WriteRegister <= 1; @(posedge clk); // write 99 to 1
		WriteData <= 4; 							 @(posedge clk); // write 4 to 1 while reading
		WriteData <= 1000; RegWrite <= 0;	 @(posedge clk); // test write while not enabled
		
		ReadRegister1 <= 31; @(posedge clk); // test to see zero contents of reg 31
		WriteRegister <= 31; WriteData <= 67; RegWrite <= 1; @(posedge clk); // test write at reg 31
		
		WriteRegister <= 3; WriteData <= 44; RegWrite <= 1; @(posedge clk); // test write at non-observed reg
		ReadRegister1 <= 3; ReadRegister2 <= 31; @(posedge clk); // test read again (validate write)
		@(posedge clk);
		$stop;
	end // initial
endmodule // regfile_testbench
