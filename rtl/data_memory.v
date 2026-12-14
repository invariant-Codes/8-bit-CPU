`timescale 1ns/1ps

module data_memory (
    input  wire       clk,
    input  wire       reset,
    input  wire       write_enable,
    input  wire [4:0] address,
    input  wire [7:0] write_data,
    output reg  [7:0] read_data,
    output wire [7:0] debug_mem0
);

    reg [7:0] mem [0:31];
    integer i;

    // For this small teaching design, reset clears all data locations.
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 32; i = i + 1)
                mem[i] <= 8'd0;
        end else if (write_enable) begin
            mem[address] <= write_data;
        end
    end

    // Asynchronous read simplifies the LDA instruction implementation.
    always @(*) begin
        read_data = mem[address];
    end

    // Debug output used by the testbench to verify the stored result.
    assign debug_mem0 = mem[0];

endmodule
