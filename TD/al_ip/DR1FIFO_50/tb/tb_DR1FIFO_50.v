`timescale 1ns/1ps

module tb_DR1FIFO_50;
    localparam integer DATA_WIDTH = 50;
    localparam integer ADDR_WIDTH = 9;
    localparam integer DEPTH      = (1 << ADDR_WIDTH);

    reg                     wrst;
    reg                     rrst;
    reg  [DATA_WIDTH-1:0]   di;
    reg                     clkw;
    reg                     clkr;
    reg                     we;
    reg                     re;
    wire [DATA_WIDTH-1:0]   dout;
    wire                    empty_flag;
    wire                    full_flag;
    wire [ADDR_WIDTH-1:0]   fifo_wrpointer;
    wire [ADDR_WIDTH-1:0]   fifo_rdpointer;

    integer err_cnt;
    integer wr_idx;
    integer rd_idx;
    integer exp_cnt;
    reg [DATA_WIDTH-1:0] exp_mem [0:8191];

    DR1FIFO_50 dut (
        .wrst(wrst),
        .rrst(rrst),
        .di(di),
        .clkw(clkw),
        .clkr(clkr),
        .we(we),
        .re(re),
        .dout(dout),
        .empty_flag(empty_flag),
        .full_flag(full_flag),
        .fifo_wrpointer(fifo_wrpointer),
        .fifo_rdpointer(fifo_rdpointer)
    );

    initial clkw = 1'b0;
    always #5 clkw = ~clkw;   // 100 MHz

    initial clkr = 1'b0;
    always #7 clkr = ~clkr;   // ~71.4 MHz

    function [15:0] f16;
        input integer v;
        begin
            f16 = v[15:0];
        end
    endfunction

    task automatic write_burst(input integer n, input [15:0] seed);
        integer i;
        begin
            for (i = 0; i < n; i = i + 1) begin
                @(negedge clkw);
                if (!full_flag) begin
                    we = 1'b1;
                    di = {18'h0, f16(seed + i), f16(seed + i + 16'h1000)};
                end else begin
                    we = 1'b0;
                    di = {DATA_WIDTH{1'b0}};
                end
                @(posedge clkw);
            end
            @(negedge clkw);
            we = 1'b0;
            di = {DATA_WIDTH{1'b0}};
        end
    endtask

    task automatic read_burst(input integer n);
        integer i;
        begin
            for (i = 0; i < n; i = i + 1) begin
                @(negedge clkr);
                re = !empty_flag;
                @(posedge clkr);
            end
            @(negedge clkr);
            re = 1'b0;
        end
    endtask

    // Scoreboard write side
    always @(posedge clkw) begin
        if (wrst) begin
            wr_idx  <= 0;
            exp_cnt <= 0;
        end else if (we && !full_flag) begin
            exp_mem[wr_idx] <= di;
            wr_idx <= wr_idx + 1;
            exp_cnt <= exp_cnt + 1;
        end
    end

    // Scoreboard read side
    always @(posedge clkr) begin
        if (rrst) begin
            rd_idx  <= 0;
        end else if (re && !empty_flag) begin
            #1;
            if (dout !== exp_mem[rd_idx]) begin
                err_cnt <= err_cnt + 1;
                $display("[%0t] ERROR: dout mismatch. exp=%h act=%h rd_idx=%0d", $time, exp_mem[rd_idx], dout, rd_idx);
            end
            rd_idx <= rd_idx + 1;
            if (exp_cnt > 0) begin
                exp_cnt <= exp_cnt - 1;
            end
        end
    end

    initial begin
        $dumpfile("TD/al_ip/DR1FIFO_50/tb/tb_DR1FIFO_50.vcd");
        $dumpvars(0, tb_DR1FIFO_50);

        wrst = 1'b1;
        rrst = 1'b1;
        di   = {DATA_WIDTH{1'b0}};
        we   = 1'b0;
        re   = 1'b0;
        err_cnt = 0;
        wr_idx = 0;
        rd_idx = 0;
        exp_cnt = 0;

        // Reset release
        repeat (4) @(posedge clkw);
        wrst <= 1'b0;
        repeat (4) @(posedge clkr);
        rrst <= 1'b0;

        // Phase 1: only write, then read
        write_burst(80, 16'h0100);
        repeat (10) @(posedge clkr);
        read_burst(50);
        repeat (10) @(posedge clkr);
        read_burst(50);

        // Phase 2: concurrent read/write
        fork
            write_burst(120, 16'h0800);
            begin
                repeat (20) @(posedge clkr);
                read_burst(120);
            end
        join

        // Phase 3: force near-full
        write_burst(DEPTH + 20, 16'h2000);
        if (!full_flag) begin
            err_cnt <= err_cnt + 1;
            $display("[%0t] ERROR: full_flag did not assert in near-full phase", $time);
        end

        // Drain all
        repeat (DEPTH + 40) begin
            @(posedge clkr);
            re <= !empty_flag;
        end
        @(posedge clkr);
        re <= 1'b0;

        // Phase 4: empty read check
        repeat (10) begin
            @(posedge clkr);
            re <= 1'b1;
        end
        @(posedge clkr);
        re <= 1'b0;
        if (!empty_flag) begin
            err_cnt <= err_cnt + 1;
            $display("[%0t] ERROR: empty_flag did not assert after drain", $time);
        end

        repeat (30) @(posedge clkw);

        if (err_cnt == 0) begin
            $display("TB PASS: DR1FIFO_50 basic behavior checks passed.");
        end else begin
            $display("TB FAIL: err_cnt = %0d", err_cnt);
        end
        $finish;
    end
endmodule

// -----------------------------------------------------------------------------
// Behavioral simulation model for DR1_LOGIC_FIFO
// This model is only for local simulation convenience when vendor macro library
// is unavailable in simulator.
// -----------------------------------------------------------------------------
module DR1_LOGIC_FIFO #(
    parameter DATA_WIDTH          = 8,
    parameter ADDR_WIDTH          = 8,
    parameter REGMODE_R           = "OUTREG",
    parameter FIRSTWRITE_RD       = "DISABLE",
    parameter ASYNC_RESET_RELEASE = "ASYNC",
    parameter CLKMODE             = "ASYNC",
    parameter SSROVERCE           = "DISABLE",
    parameter ECC_ENCODE          = "DISABLE",
    parameter ECC_DECODE          = "DISABLE"
)(
    input                       wrst,
    input                       rrst,
    input  [DATA_WIDTH-1:0]     di,
    input                       clkw,
    input                       clkr,
    input                       we,
    input  [2:0]                csw,
    output reg [DATA_WIDTH-1:0] dout,
    input                       re,
    input  [2:0]                csr,
    output                      empty_flag,
    output                      full_flag,
    output                      ecc_sbiterr,
    output                      ecc_dbiterr,
    output [ADDR_WIDTH-1:0]     fifo_wrpointer,
    output [ADDR_WIDTH-1:0]     fifo_rdpointer
);
    localparam integer DEPTH = (1 << ADDR_WIDTH);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    reg [ADDR_WIDTH:0]   wr_count;
    reg [ADDR_WIDTH:0]   rd_count;
    wire [ADDR_WIDTH:0]  level;

    assign level          = wr_count - rd_count;
    assign empty_flag     = (level == 0);
    assign full_flag      = (level == DEPTH);
    assign fifo_wrpointer = wr_count[ADDR_WIDTH-1:0];
    assign fifo_rdpointer = rd_count[ADDR_WIDTH-1:0];
    assign ecc_sbiterr    = 1'b0;
    assign ecc_dbiterr    = 1'b0;

    always @(posedge clkw or posedge wrst) begin
        if (wrst) begin
            wr_count <= {(ADDR_WIDTH+1){1'b0}};
        end else if (we && csw[0] && !full_flag) begin
            mem[wr_count[ADDR_WIDTH-1:0]] <= di;
            wr_count <= wr_count + 1'b1;
        end
    end

    always @(posedge clkr or posedge rrst) begin
        if (rrst) begin
            rd_count <= {(ADDR_WIDTH+1){1'b0}};
            dout     <= {DATA_WIDTH{1'b0}};
        end else if (re && csr[0] && !empty_flag) begin
            dout <= mem[rd_count[ADDR_WIDTH-1:0]];
            rd_count <= rd_count + 1'b1;
        end
    end
endmodule
