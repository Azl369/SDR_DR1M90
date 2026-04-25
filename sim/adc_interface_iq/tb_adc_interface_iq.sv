`timescale 1ns/1ps

module tb_adc_interface_iq;

  reg         I_sys_clk;
  reg         I_bbp_clk;
  reg         I_qec_clk;
  reg         I_reset_n;
  reg         I_fifo_reset;

  reg         swap_port_sel;
  reg [11:0]  I_P0_DATA;
  reg [11:0]  I_P0_DATA_1;
  reg         I_RX_FRAME;
  reg [3:0]   I_BBP_MODE;
  reg [1:0]   I_adc_chan_sel;
  reg         I_READ_EN;
  reg [2:0]   RX1_DATA_SEL;
  reg [2:0]   RX2_DATA_SEL;

  wire [15:0] O_data_i;
  wire [15:0] O_data_q;
  wire        O_data_en;
  wire        O_data_ch0_ch1;

  wire [11:0] O_ch0_data_i;
  wire [11:0] O_ch0_data_q;
  wire [11:0] O_ch1_data_i;
  wire [11:0] O_ch1_data_q;
  wire        O_ch_data_en;
  wire [11:0] O_dbg_p0_data_i;
  wire [11:0] O_dbg_p0_data_q;

  reg         I_fifo64_read_en;
  wire [63:0] O_fifo64_read_data;
  wire        O_fifo64_read_data_en;
  wire [10:0] O_fifo64_data_count;

  wire [15:0] O_qec_data_out_i;
  wire [15:0] O_qec_data_out_q;
  reg  [15:0] I_qec_data_in_i;
  reg  [15:0] I_qec_data_in_q;

  reg  [1:0]  I_adda_loopback;
  reg  [1:0]  I_TDD_Control;
  reg  [31:0] I_period_counter;
  reg  [31:0] I_TXNRX_R_counter1;
  reg  [31:0] I_TXNRX_R_counter2;
  reg  [31:0] I_TXNRX_R_counter3;
  reg  [31:0] I_TXNRX_R_counter4;
  reg  [31:0] I_TXNRX_R_counter5;
  reg  [31:0] I_TXNRX_R_counter6;
  reg  [31:0] I_TXNRX_R_counter7;
  reg  [31:0] I_TXNRX_R_counter8;
  reg  [31:0] I_TXNRX_F_counter1;
  reg  [31:0] I_TXNRX_F_counter2;
  reg  [31:0] I_TXNRX_F_counter3;
  reg  [31:0] I_TXNRX_F_counter4;
  reg  [31:0] I_TXNRX_F_counter5;
  reg  [31:0] I_TXNRX_F_counter6;
  reg  [31:0] I_TXNRX_F_counter7;
  reg  [31:0] I_TXNRX_F_counter8;
  reg  [31:0] I_ENABLE_R_counter1;
  reg  [31:0] I_ENABLE_R_counter2;
  reg  [31:0] I_ENABLE_R_counter3;
  reg  [31:0] I_ENABLE_R_counter4;
  reg  [31:0] I_ENABLE_R_counter5;
  reg  [31:0] I_ENABLE_R_counter6;
  reg  [31:0] I_ENABLE_R_counter7;
  reg  [31:0] I_ENABLE_R_counter8;
  reg  [31:0] I_ENABLE_F_counter1;
  reg  [31:0] I_ENABLE_F_counter2;
  reg  [31:0] I_ENABLE_F_counter3;
  reg  [31:0] I_ENABLE_F_counter4;
  reg  [31:0] I_ENABLE_F_counter5;
  reg  [31:0] I_ENABLE_F_counter6;
  reg  [31:0] I_ENABLE_F_counter7;
  reg  [31:0] I_ENABLE_F_counter8;

  wire [1:0]  O_ensm_pin_control;
  reg  [1:0]  I_ensm_pin_control;
  wire [7:0]  O_rd_data_count;
  reg  [2:0]  I_prbs_start;
  wire [1:0]  O_ch0_check_status;
  wire [16:0] O_ch0_matched_counter;
  wire [1:0]  O_ch1_check_status;
  wire [16:0] O_ch1_matched_counter;
  wire [31:0] O_prbs_error_counter3;
  wire        O_fifo64_overflow;

  // DUT
  ADC_Interface #(
    .CMOS_LVDS(2)
  ) dut (
    .I_sys_clk(I_sys_clk),
    .I_bbp_clk(I_bbp_clk),
    .I_qec_clk(I_qec_clk),
    .I_reset_n(I_reset_n),
    .I_fifo_reset(I_fifo_reset),

    .swap_port_sel(swap_port_sel),
    .I_P0_DATA(I_P0_DATA),
    .I_P0_DATA_1(I_P0_DATA_1),
    .I_RX_FRAME(I_RX_FRAME),
    .I_BBP_MODE(I_BBP_MODE),
    .I_adc_chan_sel(I_adc_chan_sel),
    .I_READ_EN(I_READ_EN),
    .RX1_DATA_SEL(RX1_DATA_SEL),
    .RX2_DATA_SEL(RX2_DATA_SEL),

    .O_data_i(O_data_i),
    .O_data_q(O_data_q),
    .O_data_en(O_data_en),
    .O_data_ch0_ch1(O_data_ch0_ch1),

    .O_ch0_data_i(O_ch0_data_i),
    .O_ch0_data_q(O_ch0_data_q),
    .O_ch1_data_i(O_ch1_data_i),
    .O_ch1_data_q(O_ch1_data_q),
    .O_ch_data_en(O_ch_data_en),
    .O_dbg_p0_data_i(O_dbg_p0_data_i),
    .O_dbg_p0_data_q(O_dbg_p0_data_q),

    .I_fifo64_read_en(I_fifo64_read_en),
    .O_fifo64_read_data(O_fifo64_read_data),
    .O_fifo64_read_data_en(O_fifo64_read_data_en),
    .O_fifo64_data_count(O_fifo64_data_count),

    .O_qec_data_out_i(O_qec_data_out_i),
    .O_qec_data_out_q(O_qec_data_out_q),
    .I_qec_data_in_i(I_qec_data_in_i),
    .I_qec_data_in_q(I_qec_data_in_q),

    .I_adda_loopback(I_adda_loopback),
    .I_TDD_Control(I_TDD_Control),
    .I_period_counter(I_period_counter),
    .I_TXNRX_R_counter1(I_TXNRX_R_counter1),
    .I_TXNRX_R_counter2(I_TXNRX_R_counter2),
    .I_TXNRX_R_counter3(I_TXNRX_R_counter3),
    .I_TXNRX_R_counter4(I_TXNRX_R_counter4),
    .I_TXNRX_R_counter5(I_TXNRX_R_counter5),
    .I_TXNRX_R_counter6(I_TXNRX_R_counter6),
    .I_TXNRX_R_counter7(I_TXNRX_R_counter7),
    .I_TXNRX_R_counter8(I_TXNRX_R_counter8),
    .I_TXNRX_F_counter1(I_TXNRX_F_counter1),
    .I_TXNRX_F_counter2(I_TXNRX_F_counter2),
    .I_TXNRX_F_counter3(I_TXNRX_F_counter3),
    .I_TXNRX_F_counter4(I_TXNRX_F_counter4),
    .I_TXNRX_F_counter5(I_TXNRX_F_counter5),
    .I_TXNRX_F_counter6(I_TXNRX_F_counter6),
    .I_TXNRX_F_counter7(I_TXNRX_F_counter7),
    .I_TXNRX_F_counter8(I_TXNRX_F_counter8),
    .I_ENABLE_R_counter1(I_ENABLE_R_counter1),
    .I_ENABLE_R_counter2(I_ENABLE_R_counter2),
    .I_ENABLE_R_counter3(I_ENABLE_R_counter3),
    .I_ENABLE_R_counter4(I_ENABLE_R_counter4),
    .I_ENABLE_R_counter5(I_ENABLE_R_counter5),
    .I_ENABLE_R_counter6(I_ENABLE_R_counter6),
    .I_ENABLE_R_counter7(I_ENABLE_R_counter7),
    .I_ENABLE_R_counter8(I_ENABLE_R_counter8),
    .I_ENABLE_F_counter1(I_ENABLE_F_counter1),
    .I_ENABLE_F_counter2(I_ENABLE_F_counter2),
    .I_ENABLE_F_counter3(I_ENABLE_F_counter3),
    .I_ENABLE_F_counter4(I_ENABLE_F_counter4),
    .I_ENABLE_F_counter5(I_ENABLE_F_counter5),
    .I_ENABLE_F_counter6(I_ENABLE_F_counter6),
    .I_ENABLE_F_counter7(I_ENABLE_F_counter7),
    .I_ENABLE_F_counter8(I_ENABLE_F_counter8),

    .O_ensm_pin_control(O_ensm_pin_control),
    .I_ensm_pin_control(I_ensm_pin_control),
    .O_rd_data_count(O_rd_data_count),
    .O_fifo64_overflow(O_fifo64_overflow),

    .I_prbs_start(I_prbs_start),
    .O_ch0_check_status(O_ch0_check_status),
    .O_ch0_matched_counter(O_ch0_matched_counter),
    .O_ch1_check_status(O_ch1_check_status),
    .O_ch1_matched_counter(O_ch1_matched_counter),
    .O_prbs_error_counter3(O_prbs_error_counter3)
  );

  // clocks
  initial begin
    I_sys_clk = 1'b0;
    forever #5 I_sys_clk = ~I_sys_clk;   // 100 MHz
  end

  initial begin
    I_bbp_clk = 1'b0;
    forever #10 I_bbp_clk = ~I_bbp_clk;  // 50 MHz
  end

  initial begin
    I_qec_clk = 1'b0;
    forever #8 I_qec_clk = ~I_qec_clk;
  end

  integer k;
  reg [11:0] i_word;
  reg [11:0] q_word;
  real ang;
  integer i_s;
  integer q_s;

  initial begin
    $dumpfile("sim_adc_interface_iq.vcd");
    $dumpvars(0, tb_adc_interface_iq);

    // defaults
    I_reset_n = 1'b0;
    I_fifo_reset = 1'b0;
    swap_port_sel = 1'b0;
    I_P0_DATA = 12'h000;
    I_P0_DATA_1 = 12'h000;
    I_RX_FRAME = 1'b0;
    I_BBP_MODE = 4'b1000;      // LVDS mode branch with frame[1:0]==2'b10 gate
    I_adc_chan_sel = 2'b01;
    I_READ_EN = 1'b1;
    RX1_DATA_SEL = 3'd0;
    RX2_DATA_SEL = 3'd0;
    I_fifo64_read_en = 1'b0;
    I_qec_data_in_i = 16'h0;
    I_qec_data_in_q = 16'h0;
    I_adda_loopback = 2'b00;
    I_TDD_Control = 2'b00;
    I_period_counter = 32'd1024;
    I_TXNRX_R_counter1 = 0; I_TXNRX_R_counter2 = 0; I_TXNRX_R_counter3 = 0; I_TXNRX_R_counter4 = 0;
    I_TXNRX_R_counter5 = 0; I_TXNRX_R_counter6 = 0; I_TXNRX_R_counter7 = 0; I_TXNRX_R_counter8 = 0;
    I_TXNRX_F_counter1 = 0; I_TXNRX_F_counter2 = 0; I_TXNRX_F_counter3 = 0; I_TXNRX_F_counter4 = 0;
    I_TXNRX_F_counter5 = 0; I_TXNRX_F_counter6 = 0; I_TXNRX_F_counter7 = 0; I_TXNRX_F_counter8 = 0;
    I_ENABLE_R_counter1 = 0; I_ENABLE_R_counter2 = 0; I_ENABLE_R_counter3 = 0; I_ENABLE_R_counter4 = 0;
    I_ENABLE_R_counter5 = 0; I_ENABLE_R_counter6 = 0; I_ENABLE_R_counter7 = 0; I_ENABLE_R_counter8 = 0;
    I_ENABLE_F_counter1 = 0; I_ENABLE_F_counter2 = 0; I_ENABLE_F_counter3 = 0; I_ENABLE_F_counter4 = 0;
    I_ENABLE_F_counter5 = 0; I_ENABLE_F_counter6 = 0; I_ENABLE_F_counter7 = 0; I_ENABLE_F_counter8 = 0;
    I_ensm_pin_control = 2'b00;
    I_prbs_start = 3'b000;

    repeat (10) @(posedge I_sys_clk);
    I_fifo_reset = 1'b1;
    I_reset_n = 1'b1;

    // Drive DDR-like single-tone data stream:
    // Q0(posedge sample) carries I=cos, Q1(negedge sample) carries Q=sin.
    for (k = 0; k < 2000; k = k + 1) begin
      ang = 2.0 * 3.141592653589793 * (k % 64) / 64.0;
      i_s = $rtoi(1500.0 * $cos(ang));
      q_s = $rtoi(1500.0 * $sin(ang));
      i_word = i_s[11:0];
      q_word = q_s[11:0];

      @(negedge I_bbp_clk);
      I_P0_DATA  <= i_word;
      I_RX_FRAME <= 1'b1;   // IDDR Q0 frame bit

      @(posedge I_bbp_clk);
      I_P0_DATA  <= q_word;
      I_RX_FRAME <= 1'b0;   // IDDR Q1 frame bit
    end

    repeat (200) @(posedge I_sys_clk);
    $finish;
  end

  always @(posedge I_sys_clk) begin
    if (O_data_en) begin
      $display("[%0t] O_data_i=%h O_data_q=%h ch=%b dbg_i=%h dbg_q=%h",
               $time, O_data_i, O_data_q, O_data_ch0_ch1, O_dbg_p0_data_i, O_dbg_p0_data_q);
    end
  end

endmodule
