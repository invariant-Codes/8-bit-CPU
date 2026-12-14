`timescale 1ns/1ps

module cpu (
    input  wire       clk,
    input  wire       reset,
    output wire [7:0] result,
    output reg        halted,
    output wire [4:0] debug_pc,
    output wire [7:0] debug_accumulator,
    output wire [7:0] debug_instruction,
    output wire [7:0] debug_mem0
);

    wire [4:0] pc_value;
    wire [4:0] pc_next;
    wire [7:0] instruction;
    wire [2:0] opcode;
    wire [4:0] operand;

    wire load_immediate;
    wire add_immediate;
    wire sub_immediate;
    wire store_memory;
    wire load_memory;
    wire output_enable;
    wire halt_instruction;
    wire and_immediate;

    wire [7:0] accumulator_value;
    wire [7:0] immediate_value;
    wire [7:0] alu_result;
    wire [7:0] memory_read_data;
    wire [7:0] accumulator_input;
    wire [1:0] alu_operation;
    wire accumulator_enable;
    wire memory_write_enable;

    reg [7:0] output_register;

    assign pc_next = pc_value + 5'd1;
    assign opcode = instruction[7:5];
    assign operand = instruction[4:0];
    assign immediate_value = {3'b000, operand};
    assign alu_operation = sub_immediate ? 2'b01 :
                           and_immediate ? 2'b10 : 2'b00;
    assign accumulator_enable = load_immediate | add_immediate |
                                sub_immediate | load_memory | and_immediate;
    assign memory_write_enable = store_memory & ~halted;
    assign result = output_register;

    assign debug_pc = pc_value;
    assign debug_accumulator = accumulator_value;
    assign debug_instruction = instruction;

    program_counter pc_unit (
        .clk(clk),
        .reset(reset),
        .enable(~halted),
        .next_pc(pc_next),
        .pc(pc_value)
    );

    instruction_memory instruction_memory_unit (
        .address(pc_value),
        .instruction(instruction)
    );

    control_unit control_unit_instance (
        .opcode(opcode),
        .load_immediate(load_immediate),
        .add_immediate(add_immediate),
        .sub_immediate(sub_immediate),
        .store_memory(store_memory),
        .load_memory(load_memory),
        .output_enable(output_enable),
        .halt_instruction(halt_instruction),
        .and_immediate(and_immediate)
    );

    alu alu_unit (
        .a(accumulator_value),
        .b(immediate_value),
        .operation(alu_operation),
        .result(alu_result)
    );

    data_memory data_memory_unit (
        .clk(clk),
        .reset(reset),
        .write_enable(memory_write_enable),
        .address(operand),
        .write_data(accumulator_value),
        .read_data(memory_read_data),
        .debug_mem0(debug_mem0)
    );

    // The accumulator input is selected according to the decoded instruction.
    assign accumulator_input = load_immediate ? immediate_value :
                               load_memory ? memory_read_data : alu_result;

    accumulator accumulator_unit (
        .clk(clk),
        .reset(reset),
        .enable(accumulator_enable & ~halted),
        .data_in(accumulator_input),
        .q(accumulator_value)
    );

    // OUT captures the accumulator; HLT prevents subsequent state updates.
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            output_register <= 8'd0;
            halted <= 1'b0;
        end else if (!halted) begin
            if (output_enable)
                output_register <= accumulator_value;

            if (halt_instruction)
                halted <= 1'b1;
        end
    end

endmodule
