`timescale 1ns/1ps

module tb_DR1FIFO_50_project_style;
    // ===== clocks / reset =====
    reg I_reset_n;
    reg I_bbp_clk;   // write clock in your snippet
    reg I_sys_clk;   // read clock in your snippet
    reg S_DATA_CLK_D0; // sampling clock (source of S_fifo_write_en_tmp)

    // ===== project-style signals =====
    reg  [1:0]  S_ensm_pin_control;
    reg  [15:0] S_fifo_write_data_i_tmp;
    reg  [15:0] S_fifo_write_data_q_tmp;
    reg         S_fifo_write_en_tmp;
    reg         S_data_fifo_read_en;
    wire [49:0] S_data_fifo_data;
    wire        S_data_fifo_empty;
    wire [7:0]  S_wr_data_count;
    wire [7:0]  S_rd_data_count;

    reg         I_READ_EN;

    integer     err_cnt;
    integer     wr_idx;
    integer     rd_idx;
    reg [49:0]  exp_mem [0:8191];

    // ===== exact instantiation style =====
    DR1FIFO_50 FIFO_50_U1
               (
                   .wrst                            (!I_reset_n),
                   .rrst                            (!I_reset_n),
                   .di                              ({18'b0,S_ensm_pin_control,S_fifo_write_data_q_tmp[13:0],S_fifo_write_data_i_tmp}),
                   .clkw                            (I_bbp_clk),
                   .clkr                            (I_sys_clk),
                   .we                              (S_fifo_write_en_tmp ),
                   .re                              (S_data_fifo_read_en),
                   .dout                            (S_data_fifo_data ),
                   .empty_flag                      (S_data_fifo_empty),
                   .full_flag                       (),
                   .fifo_wrpointer                  (S_wr_data_count),
                   .fifo_rdpointer                  (S_rd_data_count)
               );

    // ===== clock generation =====
    initial I_bbp_clk = 1'b0;
    always #5 I_bbp_clk = ~I_bbp_clk;      // 100 MHz

    initial I_sys_clk = 1'b0;
    always #7 I_sys_clk = ~I_sys_clk;      // ~71.4 MHz

    // sampling clock: use same as bbp write domain here for alignment
    initial S_DATA_CLK_D0 = 1'b0;
    always #5 S_DATA_CLK_D0 = ~S_DATA_CLK_D0;

    // ===== generate S_fifo_write_en_tmp as square wave =====
    // period = 2 sampling cycles => toggles every sample cycle: 1010...
    always @(posedge S_DATA_CLK_D0 or negedge I_reset_n) begin
        if (!I_reset_n)
            S_fifo_write_en_tmp <= 1'b0;
        else
            S_fifo_write_en_tmp <= ~S_fifo_write_en_tmp;
    end

    // drive FIFO write data in sampling domain
    always @(posedge S_DATA_CLK_D0 or negedge I_reset_n) begin
        if (!I_reset_n) begin
            S_fifo_write_data_i_tmp <= 16'h0000;
            S_fifo_write_data_q_tmp <= 16'h1000;
            S_ensm_pin_control      <= 2'b01;
        end else begin
            S_fifo_write_data_i_tmp <= S_fifo_write_data_i_tmp + 16'h1;
            S_fifo_write_data_q_tmp <= S_fifo_write_data_q_tmp + 16'h1;
            S_ensm_pin_control      <= S_ensm_pin_control + 2'b01;
        end
    end

    // copy ADC_Interface style read enable rule
    always @(posedge I_sys_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_data_fifo_read_en <= 1'b0;
        else if((S_rd_data_count > 8'd40) & I_READ_EN)
            S_data_fifo_read_en <= 1'b1;
        else
            S_data_fifo_read_en <= 1'b0;
    end

    // simple scoreboard
    always @(posedge I_bbp_clk) begin
        if (!I_reset_n) begin
            wr_idx <= 0;
        end else if (S_fifo_write_en_tmp) begin
            exp_mem[wr_idx] <= {18'b0,S_ensm_pin_control,S_fifo_write_data_q_tmp[13:0],S_fifo_write_data_i_tmp};
            wr_idx <= wr_idx + 1;
        end
    end

    always @(posedge I_sys_clk) begin
        if (!I_reset_n) begin
            rd_idx <= 0;
            err_cnt <= 0;
        end else if (S_data_fifo_read_en && !S_data_fifo_empty) begin
            #1;
            if (S_data_fifo_data !== exp_mem[rd_idx]) begin
                err_cnt <= err_cnt + 1;
                $display("[%0t] ERROR: mismatch rd_idx=%0d exp=%h act=%h", $time, rd_idx, exp_mem[rd_idx], S_data_fifo_data);
            end
            rd_idx <= rd_idx + 1;
        end
    end

    initial begin
        $dumpfile("TD/al_ip/DR1FIFO_50/tb/tb_DR1FIFO_50_project_style.vcd");
        $dumpvars(0, tb_DR1FIFO_50_project_style);

        I_reset_n = 1'b0;
        I_READ_EN = 1'b0;
        S_ensm_pin_control = 2'b0;
        S_fifo_write_data_i_tmp = 16'h0;
        S_fifo_write_data_q_tmp = 16'h0;
        S_fifo_write_en_tmp = 1'b0;
        S_data_fifo_read_en = 1'b0;
        err_cnt = 0;
        wr_idx = 0;
        rd_idx = 0;

        repeat (10) @(posedge I_bbp_clk);
        I_reset_n = 1'b1;

        repeat (60) @(posedge I_sys_clk);
        I_READ_EN = 1'b1;

        repeat (1200) @(posedge I_sys_clk);

        $display("INFO: done. wr_idx=%0d rd_idx=%0d S_wr_data_count=%0d S_rd_data_count=%0d err_cnt=%0d",
                 wr_idx, rd_idx, S_wr_data_count, S_rd_data_count, err_cnt);

        if (err_cnt == 0)
            $display("TB PASS: project-style DR1FIFO_50 simulation passed.");
        else
            $display("TB FAIL: err_cnt=%0d", err_cnt);

        $finish;
    end
endmodule

`ifndef DR1_LOGIC_FIFO_BEHAV_MODEL
`define DR1_LOGIC_FIFO_BEHAV_MODEL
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
`endif
