`timescale 1ns/1ps

module control_unit (
    input  wire [2:0] opcode,
    output reg        load_immediate,
    output reg        add_immediate,
    output reg        sub_immediate,
    output reg        store_memory,
    output reg        load_memory,
    output reg        output_enable,
    output reg        halt_instruction,
    output reg        and_immediate
);

    always @(*) begin
        // Default all controls low to avoid unintended latches.
        load_immediate  = 1'b0;
        add_immediate   = 1'b0;
        sub_immediate   = 1'b0;
        store_memory    = 1'b0;
        load_memory     = 1'b0;
        output_enable   = 1'b0;
        halt_instruction = 1'b0;
        and_immediate   = 1'b0;

        case (opcode)
            3'b000: load_immediate   = 1'b1; // LDI
            3'b001: add_immediate    = 1'b1; // ADDI
            3'b010: sub_immediate    = 1'b1; // SUBI
            3'b011: store_memory     = 1'b1; // STA
            3'b100: load_memory      = 1'b1; // LDA
            3'b101: output_enable    = 1'b1; // OUT
            3'b110: halt_instruction = 1'b1; // HLT
            3'b111: and_immediate    = 1'b1; // ANDI
            default: begin
                // All control signals remain low.
            end
        endcase
    end

endmodule
