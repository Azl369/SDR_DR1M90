`timescale 1ns/1ps

// Behavioral stub for DR1_LOGIC_IDDR used in simulation.
module DR1_LOGIC_IDDR #(
    parameter ASYNCRST = "ENABLE",
    parameter PIPEMODE = "PIPED"
) (
    output reg q0,
    output reg q1,
    input      clk,
    input      d,
    input      rst
);
    always @(posedge clk or posedge rst) begin
        if (rst) q0 <= 1'b0;
        else     q0 <= d;
    end

    always @(negedge clk or posedge rst) begin
        if (rst) q1 <= 1'b0;
        else     q1 <= d;
    end
endmodule
