`timescale 1ns/1ps

module accumulator (
    input  wire       clk,
    input  wire       reset,
    input  wire       enable,
    input  wire [7:0] data_in,
    output reg  [7:0] q
);

    always @(posedge clk or posedge reset) begin
        if (reset)
            q <= 8'd0;
        else if (enable)
            q <= data_in;
    end

endmodule
