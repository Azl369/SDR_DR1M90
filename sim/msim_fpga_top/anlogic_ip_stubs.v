// =============================================================================
// Anlogic DR1M90 IP Core Behavioral Stubs for ModelSim Simulation
// =============================================================================
`timescale 1ns/1ps

// -------------------------------------------------------------------------
// PLLF9F0D0P0_0 — PLL Stub (pass-through with lock)
// -------------------------------------------------------------------------
module PLLF9F0D0P0_0 (
    input      refclk,
    output     clk0_out,
    output     clk1_out,
    output     clk2_out,
    output reg lock
);
    // Pass refclk directly (no frequency multiplication in stub)
    assign clk0_out = refclk;
    assign clk1_out = refclk;
    assign clk2_out = refclk;

    initial begin
        lock = 1'b0;
        #200;
        lock = 1'b1;
    end
endmodule

// -------------------------------------------------------------------------
// ChipWatcher_0 — Logic Analyzer Probe Stub (no-op)
// -------------------------------------------------------------------------
module ChipWatcher_0 (
    input        clk,
    input [11:0] probe0,
    input [11:0] probe1,
    input  [1:0] probe2,
    input        probe3,
    input        probe4
);
    // No operation — just absorb probe signals
endmodule

// -------------------------------------------------------------------------
// ChipWatcher_1 — Logic Analyzer Probe Stub (no-op)
// -------------------------------------------------------------------------
module ChipWatcher_1 (
    input        clk,
    input        probe0,
    input [11:0] probe1,
    input        probe2,
    input [11:0] probe3,
    input [11:0] probe4,
    input        probe5,
    input [11:0] probe6,
    input [11:0] probe7,
    input        probe8,
    input  [3:0] probe9,
    input        probe10
);
    // No operation — just absorb probe signals
endmodule

// -------------------------------------------------------------------------
// DR1_SOFT_FIFO50 — Asynchronous FIFO 50-bit Stub
//   Behavioral dual-clock FIFO for simulation only
// -------------------------------------------------------------------------
module DR1_SOFT_FIFO50 (
    input         wrst,
    input         rrst,
    input  [49:0] di,
    input         clkw,
    input         clkr,
    input         we,
    input         re,
    output [49:0] dout,
    output        empty_flag,
    output        aempty,
    output        full_flag,
    output        afull,
    output        valid,
    output        overflow,
    output        underflow,
    output        wr_success,
    output  [7:0] rdusedw,
    output  [7:0] wrusedw,
    output        wr_rst_done,
    output        rd_rst_done
);
    // Simple behavioral FIFO
    reg [49:0] mem [0:255];
    reg [8:0] wr_ptr = 0, rd_ptr = 0;
    reg [49:0] dout_r = 0;

    wire [8:0] count = wr_ptr - rd_ptr;

    assign dout       = dout_r;
    assign empty_flag = (count == 0);
    assign full_flag  = (count >= 256);
    assign aempty     = (count <= 2);
    assign afull      = (count >= 254);
    assign rdusedw    = count[7:0];
    assign wrusedw    = count[7:0];
    assign valid      = 1'b0;
    assign overflow   = 1'b0;
    assign underflow  = 1'b0;
    assign wr_success = 1'b0;
    assign wr_rst_done= 1'b1;
    assign rd_rst_done= 1'b1;

    always @(posedge clkw) begin
        if (wrst) wr_ptr <= 0;
        else if (we && !full_flag) begin
            mem[wr_ptr[7:0]] <= di;
            wr_ptr <= wr_ptr + 1;
        end
    end

    always @(posedge clkr) begin
        if (rrst) rd_ptr <= 0;
        else if (re && !empty_flag) begin
            dout_r <= mem[rd_ptr[7:0]];
            rd_ptr <= rd_ptr + 1;
        end
    end
endmodule

// -------------------------------------------------------------------------
// Soft_FIFO_64 — Asynchronous FIFO 64-bit Stub
// -------------------------------------------------------------------------
module Soft_FIFO_64 (
    input         wrst,
    input         rrst,
    input  [63:0] di,
    input         clkw,
    input         clkr,
    input         we,
    input         re,
    output [63:0] dout,
    output        empty_flag,
    output        aempty,
    output        full_flag,
    output        afull,
    output        valid,
    output        overflow,
    output        underflow,
    output        wr_success,
    output [10:0] rdusedw,
    output [10:0] wrusedw,
    output        wr_rst_done,
    output        rd_rst_done
);
    reg [63:0] mem [0:2047];
    reg [11:0] wr_ptr = 0, rd_ptr = 0;
    reg [63:0] dout_r = 0;

    wire [11:0] count = wr_ptr - rd_ptr;

    assign dout       = dout_r;
    assign empty_flag = (count == 0);
    assign full_flag  = (count >= 2048);
    assign aempty     = (count <= 2);
    assign afull      = (count >= 2046);
    assign rdusedw    = count[10:0];
    assign wrusedw    = count[10:0];
    assign valid      = 1'b0;
    assign overflow   = 1'b0;
    assign underflow  = 1'b0;
    assign wr_success = 1'b0;
    assign wr_rst_done= 1'b1;
    assign rd_rst_done= 1'b1;

    always @(posedge clkw) begin
        if (wrst) wr_ptr <= 0;
        else if (we && !full_flag) begin
            mem[wr_ptr[10:0]] <= di;
            wr_ptr <= wr_ptr + 1;
        end
    end

    always @(posedge clkr) begin
        if (rrst) rd_ptr <= 0;
        else if (re && !empty_flag) begin
            dout_r <= mem[rd_ptr[10:0]];
            rd_ptr <= rd_ptr + 1;
        end
    end
endmodule

// -------------------------------------------------------------------------
// IQwatcher — ChipWatcher debug probe Stub (no-op)
// -------------------------------------------------------------------------
module IQwatcher (
    input [11:0] probe0,
    input [11:0] probe1,
    input  [1:0] probe2,
    input [11:0] probe3,
    input [11:0] probe4,
    input        clk
);
    // No operation
endmodule

// -------------------------------------------------------------------------
// RX_ERAM — Dual-port RAM Stub
// -------------------------------------------------------------------------
module RX_ERAM (
    output reg [31:0] doa,
    input      [31:0] dia,
    input      [13:0] addra,
    input             wea,
    input             clka,
    output reg [31:0] dob,
    input      [13:0] addrb,
    input             clkb,
    input      [31:0] dib,
    input             web
);
    // 16K x 32-bit dual-port RAM
    reg [31:0] mem [0:16383];

    always @(posedge clka) begin
        if (wea) mem[addra] <= dia;
        doa <= mem[addra];
    end

    always @(posedge clkb) begin
        if (web) mem[addrb] <= dib;
        dob <= mem[addrb];
    end
endmodule
