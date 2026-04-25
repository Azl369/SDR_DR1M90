`timescale 1ns/1ps

// =============================================================================
// DR1_LOGIC_IDDR behavioral stub for Icarus Verilog simulation
// Matches Anlogic DR1M90 DR1_LOGIC_IDDR primitive behavior
// =============================================================================
//
// PIPEMODE = "PIPED":
//   q0 captures rising-edge data,  output delayed 1 extra CLK (piped)
//   q1 captures falling-edge data, output aligned with q0 (both at posedge+1)
//
// PIPEMODE = "NONE":
//   q0 = rising-edge data  (immediate)
//   q1 = falling-edge data (immediate at next posedge)
//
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

    reg d_rise;      // Data captured on rising edge
    reg d_fall;      // Data captured on falling edge
    reg d_rise_d;    // Piped: rise data delayed 1 cycle
    reg d_fall_d;    // Piped: fall data delayed 1 cycle

    generate
        if (ASYNCRST == "ENABLE") begin : g_async

            // Capture on falling edge
            always @(negedge clk or posedge rst) begin
                if (rst)
                    d_fall <= 1'b0;
                else
                    d_fall <= d;
            end

            // Capture on rising edge + pipeline + output
            always @(posedge clk or posedge rst) begin
                if (rst) begin
                    d_rise   <= 1'b0;
                    d_rise_d <= 1'b0;
                    d_fall_d <= 1'b0;
                    q0       <= 1'b0;
                    q1       <= 1'b0;
                end else begin
                    d_rise   <= d;          // Capture rising-edge data
                    d_rise_d <= d_rise;     // Pipeline stage
                    d_fall_d <= d_fall;     // Pipeline stage (align fall with rise)

                    if (PIPEMODE == "PIPED") begin
                        q0 <= d_rise_d;     // Output piped rise data
                        q1 <= d_fall_d;     // Output piped fall data (aligned)
                    end else begin
                        q0 <= d_rise;       // Output immediate rise data
                        q1 <= d_fall;       // Output fall data (aligned at posedge)
                    end
                end
            end

        end else begin : g_sync

            always @(negedge clk) begin
                d_fall <= d;
            end

            always @(posedge clk) begin
                d_rise   <= d;
                d_rise_d <= d_rise;
                d_fall_d <= d_fall;

                if (PIPEMODE == "PIPED") begin
                    q0 <= d_rise_d;
                    q1 <= d_fall_d;
                end else begin
                    q0 <= d_rise;
                    q1 <= d_fall;
                end
            end

        end
    endgenerate

endmodule
