`timescale 1ns/1ps

module cpu_tb;

    reg clk;
    reg reset;

    wire [7:0] result;
    wire halted;
    wire [4:0] debug_pc;
    wire [7:0] debug_accumulator;
    wire [7:0] debug_instruction;
    wire [7:0] debug_mem0;

    cpu dut (
        .clk(clk),
        .reset(reset),
        .result(result),
        .halted(halted),
        .debug_pc(debug_pc),
        .debug_accumulator(debug_accumulator),
        .debug_instruction(debug_instruction),
        .debug_mem0(debug_mem0)
    );

    // 10 ns clock period.
    always #5 clk = ~clk;

    initial begin
        $dumpfile("cpu_waveform.vcd");
        $dumpvars(0, cpu_tb);

        clk = 1'b0;
        reset = 1'b1;
        #12;
        reset = 1'b0;

        wait (halted == 1'b1);
        #1;

        $display("----- Mini 8-Bit Computer Results -----");
        $display("PC                 = %0d", debug_pc);
        $display("Accumulator        = %0d", debug_accumulator);
        $display("Data memory[0]     = %0d", debug_mem0);
        $display("Output register    = %0d", result);
        $display("Halt               = %0b", halted);

        if (debug_accumulator !== 8'd25)
            $fatal(1, "FAIL: accumulator expected 25, got %0d", debug_accumulator);

        if (debug_mem0 !== 8'd25)
            $fatal(1, "FAIL: data memory[0] expected 25, got %0d", debug_mem0);

        if (result !== 8'd25)
            $fatal(1, "FAIL: output register expected 25, got %0d", result);

        if (halted !== 1'b1)
            $fatal(1, "FAIL: CPU did not halt");

        $display("PASS: all expected final-state checks passed.");
        $finish;
    end

    initial begin
        #1000;
        $fatal(1, "TIMEOUT: CPU did not reach HLT within 1000 ns");
    end

endmodule
