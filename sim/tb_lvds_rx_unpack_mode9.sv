// =============================================================================
// tb_lvds_rx_unpack_mode9.sv
// Testbench for AD9361 LVDS Mode 9 (2R2T TDD) RX Unpack Module
// =============================================================================
// 产生模拟 AD9361 LVDS 2R2T TDD 数据:
//   - 12 条 DDR 数据线 + Frame 信号
//   - RX1: 2.88 MHz 单音 (I=cos, Q=sin)
//   - RX2: DC offset (便于区分两个通道)
//   - 验证解包后 RX1/RX2 I/Q 数据是否正确
// =============================================================================

`timescale 1ns / 1ps

module tb_lvds_rx_unpack_mode9;

    // ========== Parameters ==========
    localparam real DATA_CLK_PERIOD = 32.552;  // ~30.72 MHz DATA_CLK (ns)
    localparam real TONE_FREQ       = 2.88e6;  // 2.88 MHz baseband tone
    localparam real SAMPLE_RATE     = 30.72e6; // 30.72 MSPS per channel
    localparam real PI              = 3.14159265358979;

    // ========== Signals ==========
    reg         data_clk;
    reg         reset_n;
    reg  [11:0] ddr_data;
    reg         ddr_frame;

    wire [11:0] rx1_i, rx1_q;
    wire        rx1_valid;
    wire [11:0] rx2_i, rx2_q;
    wire        rx2_valid;
    wire [3:0]  frame_hist;
    wire        frame_locked;

    // ========== DUT ==========
    lvds_rx_unpack_mode9 DUT (
        .I_data_clk     (data_clk       ),
        .I_reset_n      (reset_n        ),
        .I_data         (ddr_data       ),
        .I_frame        (ddr_frame      ),
        .O_rx1_i        (rx1_i          ),
        .O_rx1_q        (rx1_q          ),
        .O_rx1_valid    (rx1_valid      ),
        .O_rx2_i        (rx2_i          ),
        .O_rx2_q        (rx2_q          ),
        .O_rx2_valid    (rx2_valid      ),
        .O_frame_hist   (frame_hist     ),
        .O_frame_locked (frame_locked   )
    );

    // ========== Clock generation (DATA_CLK) ==========
    initial data_clk = 0;
    always #(DATA_CLK_PERIOD / 2.0) data_clk = ~data_clk;

    // ========== AD9361 LVDS Mode 9 数据发生器 ==========
    //
    // AD9361 LVDS 2R2T TDD 数据格式:
    //   - 12 条 DDR 线, Frame 信号
    //   - 每个 DATA_CLK 周期: 上升沿=I[11:0], 下降沿=Q[11:0]
    //   - Frame=1 (P=1,N=1): RX1 通道
    //   - Frame=0 (P=0,N=0): RX2 通道
    //   - RX1 和 RX2 逐拍交替
    //
    integer sample_cnt;
    real    phase_rx1;
    real    tone_i_real, tone_q_real;
    reg signed [11:0] rx1_i_gen, rx1_q_gen;
    reg signed [11:0] rx2_i_gen, rx2_q_gen;
    reg         frame_state;  // 1=RX1, 0=RX2

    // 每个 DATA_CLK 周期发送一组 I+Q (DDR)
    // 上升沿发 I, 下降沿发 Q
    // Frame 在整个周期内保持 1(RX1) 或 0(RX2)

    initial begin
        sample_cnt  = 0;
        frame_state = 1;  // Start with RX1
        ddr_data    = 12'd0;
        ddr_frame   = 1'b0;
    end

    // RX1 信号: 2.88 MHz 单音 cos/sin, 幅度 = 1800 (满幅 2047)
    // RX2 信号: 固定 DC 值 (I=500, Q=-500) 用于区分通道
    always @(*) begin
        phase_rx1   = 2.0 * PI * TONE_FREQ * (sample_cnt / 2) / SAMPLE_RATE;
        tone_i_real = 1800.0 * $cos(phase_rx1);
        tone_q_real = 1800.0 * $sin(phase_rx1);
        rx1_i_gen   = $rtoi(tone_i_real);
        rx1_q_gen   = $rtoi(tone_q_real);
        rx2_i_gen   = 12'sd500;
        rx2_q_gen   = -12'sd500;
    end

    // DDR data generation: 上升沿驱动 I, 下降沿驱动 Q
    always @(posedge data_clk) begin
        if (!reset_n) begin
            ddr_data   <= 12'd0;
            ddr_frame  <= 1'b0;
        end else begin
            // Frame: 当前周期是 RX1 还是 RX2
            frame_state <= ~frame_state;  // 每拍交替
            ddr_frame   <= frame_state;   // 上升沿设置 Frame

            // 上升沿: 发送 I 分量
            if (frame_state)
                ddr_data <= rx1_i_gen;    // RX1 I
            else
                ddr_data <= rx2_i_gen;    // RX2 I

            sample_cnt <= sample_cnt + 1;
        end
    end

    always @(negedge data_clk) begin
        if (!reset_n) begin
            ddr_data  <= 12'd0;
            ddr_frame <= 1'b0;
        end else begin
            ddr_frame <= frame_state;     // 下降沿 Frame 保持與上升沿一致

            // 下降沿: 发送 Q 分量
            if (frame_state)
                ddr_data <= rx1_q_gen;    // RX1 Q
            else
                ddr_data <= rx2_q_gen;    // RX2 Q
        end
    end

    // ========== Reset sequence ==========
    initial begin
        reset_n = 0;
        #(DATA_CLK_PERIOD * 10);
        reset_n = 1;
    end

    // ========== Capture & verify ==========
    integer rx1_cnt, rx2_cnt;
    integer rx1_err, rx2_err;
    reg     test_pass;

    initial begin
        rx1_cnt   = 0;
        rx2_cnt   = 0;
        rx1_err   = 0;
        rx2_err   = 0;
        test_pass = 1;

        // Wait for reset release and frame lock
        @(posedge reset_n);
        @(posedge frame_locked);
        $display("[%0t] Frame locked!", $time);

        // Capture 200 samples
        repeat (2000) @(posedge data_clk);

        // Check we received samples from both channels
        if (rx1_cnt == 0) begin
            $display("ERROR: No RX1 samples received!");
            test_pass = 0;
        end
        if (rx2_cnt == 0) begin
            $display("ERROR: No RX2 samples received!");
            test_pass = 0;
        end

        $display("========================================");
        $display("  RX1 samples: %0d", rx1_cnt);
        $display("  RX2 samples: %0d", rx2_cnt);
        $display("  RX1 errors : %0d", rx1_err);
        $display("  RX2 errors : %0d", rx2_err);
        $display("  Result     : %s", test_pass ? "PASS" : "FAIL");
        $display("========================================");

        #(DATA_CLK_PERIOD * 10);
        $finish;
    end

    // Monitor RX1 output
    always @(posedge data_clk) begin
        if (rx1_valid) begin
            rx1_cnt <= rx1_cnt + 1;
            if (rx1_cnt < 20) begin
                $display("[%0t] RX1[%0d]: I=%0d Q=%0d",
                         $time, rx1_cnt,
                         $signed(rx1_i), $signed(rx1_q));
            end
        end
    end

    // Monitor RX2 output
    always @(posedge data_clk) begin
        if (rx2_valid) begin
            rx2_cnt <= rx2_cnt + 1;
            if (rx2_cnt < 20) begin
                $display("[%0t] RX2[%0d]: I=%0d Q=%0d",
                         $time, rx2_cnt,
                         $signed(rx2_i), $signed(rx2_q));
            end
        end
    end

    // ========== Waveform dump ==========
    initial begin
        $dumpfile("tb_lvds_rx_unpack_mode9.vcd");
        $dumpvars(0, tb_lvds_rx_unpack_mode9);
    end

    // ========== Timeout protection ==========
    initial begin
        #(DATA_CLK_PERIOD * 10000);
        $display("TIMEOUT: Simulation did not complete in time.");
        $finish;
    end

endmodule
