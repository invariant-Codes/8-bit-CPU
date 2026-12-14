`timescale 1ns/1ps

module instruction_memory (
    input  wire [4:0] address,
    output reg  [7:0] instruction
);

    reg [7:0] mem [0:31];
    integer i;

    // The default program calculates 10 + 20 - 5, stores 25,
    // reads it back, sends it to OUT, and halts.
    // Instruction format: {opcode[2:0], operand[4:0]}.
    initial begin
        for (i = 0; i < 32; i = i + 1)
            mem[i] = 8'hC0;  // HLT fills unused locations

        mem[0] = 8'h0A;  // LDI  10
        mem[1] = 8'h34;  // ADDI 20
        mem[2] = 8'h45;  // SUBI 5
        mem[3] = 8'h60;  // STA  0
        mem[4] = 8'h80;  // LDA  0
        mem[5] = 8'hA0;  // OUT
        mem[6] = 8'hC0;  // HLT
    end

    always @(*) begin
        instruction = mem[address];
    end

endmodule
