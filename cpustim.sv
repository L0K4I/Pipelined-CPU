`timescale 1ps/1ps 
module cpustim();
	logic clk, reset;

    CPU dut (.clk, .reset);

    initial $timeformat(-9, 2, "ns", 10);

    parameter CLOCK_PERIOD = 10000;
    initial begin
        clk <= 0;
        forever #(CLOCK_PERIOD/2) clk <= ~clk;
    end

    initial begin
        reset <= 1; @(posedge clk);
        reset <= 0; repeat(800) @(posedge clk);
        $stop;
    end
endmodule
