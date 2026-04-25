// =============================================================================
// Anlogic DR1M90 Primitive Behavioral Stubs for ModelSim Simulation
// =============================================================================
`timescale 1ns/1ps

// -------------------------------------------------------------------------
// DR1_PHY_GSR — Global Set/Reset (provides gsrn for IDDR etc.)
// -------------------------------------------------------------------------
module DR1_PHY_GSR (gsrn);
    output gsrn;
    reg    gsrn_r = 1'b0;
    assign gsrn = gsrn_r;
    initial begin
        gsrn_r = 1'b0;
        #100;
        gsrn_r = 1'b1;
    end
endmodule

// -------------------------------------------------------------------------
// DR1_LOGIC_BUFG — Global Clock Buffer (pass-through)
// -------------------------------------------------------------------------
module DR1_LOGIC_BUFG (
    output o,
    input  i
);
    assign o = i;
endmodule

// -------------------------------------------------------------------------
// DR1_LOGIC_IOTRIBUF — Bidirectional I/O Tri-state Buffer
//   t=1: io is high-Z (input mode), o reads io
//   t=0: io driven by i (output mode), o reads io
// -------------------------------------------------------------------------
module DR1_LOGIC_IOTRIBUF (
    output o,
    inout  io,
    input  i,
    input  t
);
    assign io = t ? 1'bz : i;
    assign o  = io;
endmodule

// -------------------------------------------------------------------------
// DR1_LOGIC_IDDR — DDR Input Register
//   PIPEMODE = "PIPED": 2-cycle pipeline (capture + pipe), q0/q1 aligned
//   PIPEMODE = "NONE":  1-cycle (immediate)
//   q0 = rising-edge data, q1 = falling-edge data
// -------------------------------------------------------------------------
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
    reg d_rise, d_fall;
    reg d_rise_d, d_fall_d;

    generate
        if (ASYNCRST == "ENABLE") begin : g_async
            always @(negedge clk or posedge rst)
                if (rst) d_fall <= 1'b0;
                else     d_fall <= d;

            always @(posedge clk or posedge rst) begin
                if (rst) begin
                    d_rise   <= 1'b0;
                    d_rise_d <= 1'b0;
                    d_fall_d <= 1'b0;
                    q0       <= 1'b0;
                    q1       <= 1'b0;
                end else begin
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
        end else begin : g_sync
            always @(negedge clk)
                d_fall <= d;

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

// -------------------------------------------------------------------------
// DR1_PHY_GCLK — Glitch-free Clock Mux (2-input)
//   clkin[1:0]: two clock inputs
//   seln[1:0]:  low-active one-hot select
//     seln=2'b10 → select clkin[0]
//     seln=2'b01 → select clkin[1]
//   cen[1:0]:   low-active clock enable (00 = both enabled)
//   drct[1:0]:  direct mode (00 = glitch-free)
// -------------------------------------------------------------------------
module DR1_PHY_GCLK (
    input  [1:0] clkin,
    input  [1:0] seln,
    input  [1:0] cen,
    input  [1:0] drct,
    output       clkout
);
    // Simplified: select based on seln (ignore cen/drct for behavioral sim)
    assign clkout = (seln == 2'b10) ? clkin[0] :
                    (seln == 2'b01) ? clkin[1] :
                    clkin[0]; // default
endmodule

// -------------------------------------------------------------------------
// DR1_LOGIC_ODDR — DDR Output Register
//   d0 = data for rising edge,  d1 = data for falling edge
//   q  = DDR output
// -------------------------------------------------------------------------
module DR1_LOGIC_ODDR #(
    parameter ASYNCRST = "ENABLE"
) (
    output reg q,
    input      d0,
    input      d1,
    input      clk,
    input      rst
);
    generate
        if (ASYNCRST == "ENABLE") begin : g_async
            always @(posedge clk or posedge rst)
                if (rst) q <= 1'b0;
                else     q <= d0;

            always @(negedge clk or posedge rst)
                if (rst) q <= 1'b0;
                else     q <= d1;
        end else begin : g_sync
            always @(posedge clk) q <= d0;
            always @(negedge clk) q <= d1;
        end
    endgenerate
endmodule
