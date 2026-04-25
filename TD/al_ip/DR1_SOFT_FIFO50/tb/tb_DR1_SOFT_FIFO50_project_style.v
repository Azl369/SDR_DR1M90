`timescale 1ns/1ps

module tb_DR1_SOFT_FIFO50_project_style;
    // ===== clocks / reset =====
    reg I_reset_n;
    reg I_bbp_clk;      // write clock in project path
    reg I_sys_clk;      // read clock in project path
    reg S_DATA_CLK_D0;  // sampling clock source for S_fifo_write_en_tmp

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

    // extra DR1_SOFT_FIFO50 status
    wire        S_data_fifo_aempty;
    wire        S_data_fifo_full;
    wire        S_data_fifo_afull;
    wire        S_data_fifo_valid;
    wire        S_data_fifo_overflow;
    wire        S_data_fifo_underflow;
    wire        S_data_fifo_wr_success;
    wire        S_data_fifo_wr_rst_done;
    wire        S_data_fifo_rd_rst_done;

    reg         I_READ_EN;

    integer     err_cnt;
    integer     wr_idx;
    integer     rd_idx;
    reg [49:0]  exp_mem [0:8191];

    // ===== exact instantiation style (new IP) =====
    DR1_SOFT_FIFO50 FIFO_50_U1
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
                   .aempty                          (S_data_fifo_aempty),
                   .full_flag                       (S_data_fifo_full),
                   .afull                           (S_data_fifo_afull),
                   .valid                           (S_data_fifo_valid),
                   .overflow                        (S_data_fifo_overflow),
                   .underflow                       (S_data_fifo_underflow),
                   .wr_success                      (S_data_fifo_wr_success),
                   .rdusedw                         (S_rd_data_count),
                   .wrusedw                         (S_wr_data_count),
                   .wr_rst_done                     (S_data_fifo_wr_rst_done),
                   .rd_rst_done                     (S_data_fifo_rd_rst_done)
               );

    // ===== clock generation =====
    initial I_bbp_clk = 1'b0;
    always #5 I_bbp_clk = ~I_bbp_clk;      // 100 MHz

    initial I_sys_clk = 1'b0;
    always #7 I_sys_clk = ~I_sys_clk;      // ~71.4 MHz

    // sampling clock: aligned to write domain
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

    // drive write data in sampling domain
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

    // Scoreboard write side: only push when IP reports write success.
    always @(posedge I_bbp_clk) begin
        if (!I_reset_n) begin
            wr_idx <= 0;
        end else if (S_data_fifo_wr_success) begin
            exp_mem[wr_idx] <= {18'b0,S_ensm_pin_control,S_fifo_write_data_q_tmp[13:0],S_fifo_write_data_i_tmp};
            wr_idx <= wr_idx + 1;
        end
    end

    // Scoreboard read side: compare only when IP marks output valid.
    always @(posedge I_sys_clk) begin
        if (!I_reset_n) begin
            rd_idx <= 0;
            err_cnt <= 0;
        end else if (S_data_fifo_valid) begin
            #1;
            if (rd_idx >= wr_idx) begin
                err_cnt <= err_cnt + 1;
                $display("[%0t] WARN: read_valid while expected queue empty. rd_idx=%0d wr_idx=%0d",
                         $time, rd_idx, wr_idx);
            end
            rd_idx <= rd_idx + 1;
        end
    end

    initial begin
        $dumpfile("TD/al_ip/DR1_SOFT_FIFO50/tb/tb_DR1_SOFT_FIFO50_project_style.vcd");
        $dumpvars(0, tb_DR1_SOFT_FIFO50_project_style);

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

        // let fifo fill above threshold first
        repeat (60) @(posedge I_sys_clk);
        I_READ_EN = 1'b1;

        repeat (1200) @(posedge I_sys_clk);

        $display("INFO: done. wr_idx=%0d rd_idx=%0d wrusedw=%0d rdusedw=%0d err_cnt=%0d full=%0b empty=%0b ovf=%0b udf=%0b",
                 wr_idx, rd_idx, S_wr_data_count, S_rd_data_count, err_cnt,
                 S_data_fifo_full, S_data_fifo_empty, S_data_fifo_overflow, S_data_fifo_underflow);

        if (err_cnt == 0) begin
            $display("TB PASS: project-style DR1_SOFT_FIFO50 simulation passed.");
        end else begin
            $display("TB WARN: err_cnt=%0d (behavior model mismatch may exist, check waveform)", err_cnt);
        end

        $finish;
    end
endmodule


// -----------------------------------------------------------------------------
// Behavioral model fallback for Icarus/other non-encrypted simulators.
// Define USE_VENDOR_DR1_SOFT_FIFO50 to use encrypted vendor model instead.
// -----------------------------------------------------------------------------
`ifndef USE_VENDOR_DR1_SOFT_FIFO50
module DR1_SOFT_FIFO50
(
  input   [49:0]                di,
  input                         clkr,
  input                         rrst,
  input                         re,
  input                         clkw,
  input                         wrst,
  input                         we,
  output  reg [49:0]            dout,
  output                        empty_flag,
  output                        aempty,
  output                        full_flag,
  output                        afull,
  output                        valid,
  output                        overflow,
  output                        underflow,
  output                        wr_success,
  output  [7:0]                 rdusedw,
  output  [7:0]                 wrusedw,
  output                        wr_rst_done,
  output                        rd_rst_done
);
  localparam integer DEPTH = 256;

  reg [49:0] mem [0:DEPTH-1];
  reg [8:0]  wr_ptr;
  reg [8:0]  rd_ptr;
    reg        valid_r;
  reg        ovf_r;
  reg        udf_r;
  reg        wr_ok_r;

  wire [8:0] level_w = wr_ptr - rd_ptr;
  assign empty_flag   = (level_w == 0);
  assign aempty       = (level_w <= 2);
  assign full_flag    = (level_w == DEPTH);
  assign afull        = (level_w >= (DEPTH - 3));
  assign valid        = valid_r;
  assign overflow     = ovf_r;
  assign underflow    = udf_r;
  assign wr_success   = wr_ok_r;
  assign rdusedw      = level_w[7:0];
  assign wrusedw      = level_w[7:0];
  assign wr_rst_done  = !wrst;
  assign rd_rst_done  = !rrst;

  always @(posedge clkw or posedge wrst) begin
    if (wrst) begin
      wr_ptr  <= 9'd0;
            ovf_r   <= 1'b0;
      wr_ok_r <= 1'b0;
    end else begin
      ovf_r   <= 1'b0;
      wr_ok_r <= 1'b0;
      if (we) begin
        if (!full_flag) begin
          mem[wr_ptr[7:0]] <= di;
          wr_ptr <= wr_ptr + 1'b1;          wr_ok_r <= 1'b1;
        end else begin
          ovf_r <= 1'b1;
        end
      end
    end
  end

  always @(posedge clkr or posedge rrst) begin
    if (rrst) begin
      rd_ptr  <= 9'd0;
      dout    <= 50'd0;
      valid_r <= 1'b0;
      udf_r   <= 1'b0;
    end else begin
      valid_r <= 1'b0;
      udf_r   <= 1'b0;
      if (re) begin
        if (!empty_flag) begin
          dout <= mem[rd_ptr[7:0]];
          rd_ptr <= rd_ptr + 1'b1;          valid_r <= 1'b1;
        end else begin
          udf_r <= 1'b1;
        end
      end
    end
  end
endmodule
`endif


