// =============================================================================
// lvds_rx_unpack_mode9.v
// AD9361 LVDS Mode 9 (2R2T TDD) RX Data Unpack Module
// =============================================================================
//
// AD9361 LVDS 2R2T TDD (Mode 9) 数据格式:
//   - 12 条 LVDS 数据线同时有效 (P1 port[5:0] = D[11:6], P0 port[5:0] = D[5:0])
//   - DDR 采样: 上升沿 = I 分量 (12-bit), 下降沿 = Q 分量 (12-bit)
//   - FRAME 信号交替指示通道: Frame=1 → RX1, Frame=0 → RX2
//   - 每个 DATA_CLK 周期输出一组完整的 12-bit I + 12-bit Q
//   - RX1 和 RX2 逐拍交替
//
// 信号说明:
//   - I_data[11:0]: 来自 IOTRIBUF 输出的 12 条数据线
//     [11:6] = P1 port (I_RX_D[5:0]_P)
//     [5:0]  = P0 port (O_TX_D[5:0]_P)
//   - I_frame: 来自 IOTRIBUF 输出的帧信号 (RX_FRAME_P)
//   - I_data_clk: AD9361 DATA_CLK (经 BUFG 后)
//
// 时序 (PIPED IDDR + 1级寄存器 = 2拍延迟, frame 同步对齐):
//   DATA_CLK  : _/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_/‾\_/‾\
//   Frame DDR : H H L L H H L L   (2个半周期 per channel)
//   IDDR out  :   |RX1|RX2|RX1|RX2|   (每拍一组 I+Q)
//   frame_hist:     0011 1100 0011 1100
//   valid out :       v1  v2  v1  v2
//
// =============================================================================

`timescale 1ns / 1ps

module lvds_rx_unpack_mode9 (
    // Clock & Reset
    input               I_data_clk      ,   // AD9361 DATA_CLK (via BUFG)
    input               I_reset_n       ,   // Active-low async reset

    // LVDS DDR input (post-IOTRIBUF, pre-IDDR)
    input       [11:0]  I_data          ,   // 12-bit DDR data from S_RX_PDATA12
    input               I_frame         ,   // DDR frame signal from S_RX_PFRAME

    // Unpacked RX1 (CH0) output
    output reg  [11:0]  O_rx1_i         ,   // RX1 I-channel, 12-bit signed
    output reg  [11:0]  O_rx1_q         ,   // RX1 Q-channel, 12-bit signed
    output reg          O_rx1_valid     ,   // RX1 I/Q sample valid pulse

    // Unpacked RX2 (CH1) output
    output reg  [11:0]  O_rx2_i         ,   // RX2 I-channel, 12-bit signed
    output reg  [11:0]  O_rx2_q         ,   // RX2 Q-channel, 12-bit signed
    output reg          O_rx2_valid     ,   // RX2 I/Q sample valid pulse

    // Debug / status
    output reg  [3:0]   O_frame_hist    ,   // Frame history for debug
    output reg          O_frame_locked      // Frame pattern locked
);

    // =========================================================================
    // Stage 1: IDDR — 将 DDR 数据分离为上升沿和下降沿
    // =========================================================================
    wire [11:0] iddr_q0;    // Rising edge (I component)
    wire [11:0] iddr_q1;    // Falling edge (Q component)
    wire        frame_q0;   // Frame rising edge
    wire        frame_q1;   // Frame falling edge

`ifdef ANLOGIC_DR1
    // Anlogic DR1M90: 使用 DR1_LOGIC_IDDR 原语
    genvar gi;
    generate
        for (gi = 0; gi < 12; gi = gi + 1) begin : G_DATA_IDDR
            DR1_LOGIC_IDDR #(
                .ASYNCRST ("ENABLE"),
                .PIPEMODE ("PIPED")
            ) U_IDDR_DATA (
                .q0  (iddr_q0[gi]   ),
                .q1  (iddr_q1[gi]   ),
                .clk (I_data_clk    ),
                .d   (I_data[gi]    ),
                .rst (~I_reset_n    )
            );
        end
    endgenerate

    DR1_LOGIC_IDDR #(
        .ASYNCRST ("ENABLE"),
        .PIPEMODE ("PIPED")
    ) U_IDDR_FRAME (
        .q0  (frame_q0      ),
        .q1  (frame_q1      ),
        .clk (I_data_clk    ),
        .d   (I_frame       ),
        .rst (~I_reset_n    )
    );
`else
    // Generic fallback: 用于仿真 / 非 Anlogic 平台
    reg [11:0] sim_iddr_q0;
    reg [11:0] sim_iddr_q1;
    reg [11:0] sim_iddr_q0_d;
    reg [11:0] sim_iddr_q1_d;
    reg        sim_frame_q0;
    reg        sim_frame_q1;
    reg        sim_frame_q0_d;
    reg        sim_frame_q1_d;

    always @(posedge I_data_clk) begin
        sim_iddr_q0   <= I_data;
        sim_frame_q0  <= I_frame;
        // PIPED mode: one extra register stage to align rise/fall
        sim_iddr_q0_d <= sim_iddr_q0;
        sim_iddr_q1_d <= sim_iddr_q1;
        sim_frame_q0_d <= sim_frame_q0;
        sim_frame_q1_d <= sim_frame_q1;
    end
    always @(negedge I_data_clk) begin
        sim_iddr_q1   <= I_data;
        sim_frame_q1  <= I_frame;
    end

    assign iddr_q0  = sim_iddr_q0_d;
    assign iddr_q1  = sim_iddr_q1_d;
    assign frame_q0 = sim_frame_q0_d;
    assign frame_q1 = sim_frame_q1_d;
`endif

    // =========================================================================
    // Stage 2: Pipeline register (对齐 IDDR 输出)
    // =========================================================================
    reg [11:0] data_p_dly;      // IDDR rising edge, delayed 1 clk
    reg [11:0] data_n_dly;      // IDDR falling edge, delayed 1 clk
    reg [3:0]  frame_hist;      // Frame history: {prev_P, prev_N, curr_P, curr_N}

    always @(posedge I_data_clk or negedge I_reset_n) begin
        if (!I_reset_n) begin
            data_p_dly  <= 12'd0;
            data_n_dly  <= 12'd0;
            frame_hist  <= 4'd0;
        end else begin
            data_p_dly  <= iddr_q0;
            data_n_dly  <= iddr_q1;
            frame_hist  <= {frame_hist[1:0], frame_q0, frame_q1};
        end
    end

    // =========================================================================
    // Stage 3: Frame decode — 识别 RX1 / RX2 通道
    // =========================================================================
    //
    // frame_hist = {prev_frame_P, prev_frame_N, curr_frame_P, curr_frame_N}
    //
    // AD9361 2R2T TDD LVDS frame pattern:
    //   RX1 slot: Frame=1 (P=1, N=1) → frame_hist 进入 xx11 状态
    //   RX2 slot: Frame=0 (P=0, N=0) → frame_hist 进入 xx00 状态
    //
    //   frame_hist = 4'b0011: 上一拍=00(RX2), 本拍=11(RX1) → RX1 数据有效
    //   frame_hist = 4'b1100: 上一拍=11(RX1), 本拍=00(RX2) → RX2 数据有效
    //   frame_hist = 4'b1111: RX1 连续（如果帧周期 > 1 clock）
    //   frame_hist = 4'b0000: RX2 连续（如果帧周期 > 1 clock）
    //
    wire is_rx1_transition = (frame_hist == 4'b0011);   // 00→11: RX1 起始
    wire is_rx2_transition = (frame_hist == 4'b1100);   // 11→00: RX2 起始
    wire is_rx1_continue   = (frame_hist == 4'b1111);   // 11→11: RX1 持续
    wire is_rx2_continue   = (frame_hist == 4'b0000);   // 00→00: RX2 持续

    // =========================================================================
    // Stage 4: Frame lock 状态机
    // =========================================================================
    // 检测到首次有效帧跳变后锁定
    reg frame_locked;

    always @(posedge I_data_clk or negedge I_reset_n) begin
        if (!I_reset_n)
            frame_locked <= 1'b0;
        else if (is_rx1_transition | is_rx2_transition)
            frame_locked <= 1'b1;
    end

    // =========================================================================
    // Stage 5: 数据输出 — 按通道分离
    // =========================================================================
    //
    // data_p_dly[11:0] = I 分量 (所有 12 条 IDDR 上升沿输出)
    //   [11:6] = P1 port (I_RX_D[5:0]_P) = D[11:6]
    //   [5:0]  = P0 port (O_TX_D[5:0]_P) = D[5:0]
    //
    // data_n_dly[11:0] = Q 分量 (所有 12 条 IDDR 下降沿输出)
    //   同上位序
    //

    // RX1 输出
    always @(posedge I_data_clk or negedge I_reset_n) begin
        if (!I_reset_n) begin
            O_rx1_i     <= 12'd0;
            O_rx1_q     <= 12'd0;
            O_rx1_valid <= 1'b0;
        end else if (frame_locked && is_rx1_transition) begin
            O_rx1_i     <= data_p_dly;
            O_rx1_q     <= data_n_dly;
            O_rx1_valid <= 1'b1;
        end else begin
            O_rx1_valid <= 1'b0;
        end
    end

    // RX2 输出
    always @(posedge I_data_clk or negedge I_reset_n) begin
        if (!I_reset_n) begin
            O_rx2_i     <= 12'd0;
            O_rx2_q     <= 12'd0;
            O_rx2_valid <= 1'b0;
        end else if (frame_locked && is_rx2_transition) begin
            O_rx2_i     <= data_p_dly;
            O_rx2_q     <= data_n_dly;
            O_rx2_valid <= 1'b1;
        end else begin
            O_rx2_valid <= 1'b0;
        end
    end

    // =========================================================================
    // Debug 输出
    // =========================================================================
    always @(posedge I_data_clk or negedge I_reset_n) begin
        if (!I_reset_n) begin
            O_frame_hist   <= 4'd0;
            O_frame_locked <= 1'b0;
        end else begin
            O_frame_hist   <= frame_hist;
            O_frame_locked <= frame_locked;
        end
    end

endmodule
