`timescale 1ns/1ps

module program_counter (
    input  wire       clk,
    input  wire       reset,
    input  wire       enable,
    input  wire [4:0] next_pc,
    output reg  [4:0] pc
);

    always @(posedge clk or posedge reset) begin
        if (reset)
            pc <= 5'd0;
        else if (enable)
            pc <= next_pc;
    end

endmodule
