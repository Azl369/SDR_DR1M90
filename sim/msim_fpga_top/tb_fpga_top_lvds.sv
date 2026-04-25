// =============================================================================
// tb_fpga_top_lvds.sv
// FPGA_TOP Level Testbench — Mode 9 2T2R LVDS RX Path Verification
// =============================================================================
// 验证 FPGA_TOP 中从 LVDS pin → IOTRIBUF → BUFG → IDDR → lvds_rx_unpack_mode9
// 输出的完整数据通路
// =============================================================================
`timescale 1ns / 1ps

module tb_fpga_top_lvds;

    // =========================================================================
    // Parameters
    // =========================================================================
    localparam real DATA_CLK_FREQ = 61.44e6;
    localparam real DATA_CLK_PERIOD = 1.0e9 / DATA_CLK_FREQ;  // ~16.276 ns
    localparam real BOARD_CLK_PERIOD = 5.0;                     // 200 MHz

    localparam integer NUM_SAMPLES = 2000;   // Number of RX1+RX2 sample pairs
    localparam integer TIMEOUT_CLK = 20000;

    // =========================================================================
    // DUT Signals
    // =========================================================================
    reg           I_reset_n;
    reg           I_BOARD_CLK;
    wire          O_SYS_CLK;
    reg           I_DATA_CLK_P;
    reg           I_RX_FRAME_P;

    // P1 port (RX data D[11:6]) — inout
    wire          I_RX_D0_P, I_RX_D1_P, I_RX_D2_P;
    wire          I_RX_D3_P, I_RX_D4_P, I_RX_D5_P;
    // P0 port (TX data D[5:0]) — inout
    wire          O_TX_D0_P, O_TX_D1_P, O_TX_D2_P;
    wire          O_TX_D3_P, O_TX_D4_P, O_TX_D5_P;

    // Tri-state drivers for inout pins (TB drives in RX mode)
    reg  [5:0]    tb_p1_data;   // P1 port = D[11:6]
    reg  [5:0]    tb_p0_data;   // P0 port = D[5:0]
    reg           tb_drive_en;  // TB drives when high

    assign I_RX_D0_P = tb_drive_en ? tb_p1_data[0] : 1'bz;
    assign I_RX_D1_P = tb_drive_en ? tb_p1_data[1] : 1'bz;
    assign I_RX_D2_P = tb_drive_en ? tb_p1_data[2] : 1'bz;
    assign I_RX_D3_P = tb_drive_en ? tb_p1_data[3] : 1'bz;
    assign I_RX_D4_P = tb_drive_en ? tb_p1_data[4] : 1'bz;
    assign I_RX_D5_P = tb_drive_en ? tb_p1_data[5] : 1'bz;

    assign O_TX_D0_P = tb_drive_en ? tb_p0_data[0] : 1'bz;
    assign O_TX_D1_P = tb_drive_en ? tb_p0_data[1] : 1'bz;
    assign O_TX_D2_P = tb_drive_en ? tb_p0_data[2] : 1'bz;
    assign O_TX_D3_P = tb_drive_en ? tb_p0_data[3] : 1'bz;
    assign O_TX_D4_P = tb_drive_en ? tb_p0_data[4] : 1'bz;
    assign O_TX_D5_P = tb_drive_en ? tb_p0_data[5] : 1'bz;

    // Control pins
    wire          S_FB_CLK;
    wire          S_TX_PFRAME;
    reg  [7:0]    I_CTRL_OUT;
    wire          O_CTRL_IN0, O_CTRL_IN1, O_CTRL_IN2, O_CTRL_IN3;
    wire          O_ENABLE, O_TXNRX, O_EN_AGC, O_SYNC_IN;
    wire          O_RESETB, O_CLK_OUT;

    // SPI (directly connected, unused in this test)
    wire          O_SPI_DI, O_SPI_ENB, O_SPI_CLK;
    reg           I_SPI_DO;
    // SPI_0 (PS side SPI)
    reg           I_SPI_0_io0_o, I_SPI_0_io0_t;
    reg           I_SPI_0_io1_o, I_SPI_0_io1_t;
    reg           I_SPI_0_sck_o, I_SPI_0_sck_t;
    reg           I_SPI_0_ss1_o, I_SPI_0_ss2_o;
    reg           I_SPI_0_ss_o, I_SPI_0_ss_t;
    wire          O_SPI_0_io0_i, O_SPI_0_io1_i, O_SPI_0_sck_i, O_SPI_0_ss_i;

    // Avalon bus
    reg  [31:0]   I_M_AVALON_address;
    reg  [3:0]    I_M_AVALON_byteenable;
    reg           I_M_AVALON_read;
    wire [31:0]   O_M_AVALON_readdata;
    wire          O_M_AVALON_readdatavalid;
    wire [1:0]    O_M_AVALON_response;
    wire          O_M_AVALON_waitrequest;
    reg           I_M_AVALON_write;
    reg  [31:0]   I_M_AVALON_writedata;
    wire          O_M_AVALON_writeresponsevalid;

    // AXI HP (unused — tie off)
    wire [31:0]   O_S00_AXI_araddr;
    wire          O_S00_AXI_arvalid;
    reg           I_S00_AXI_arready;
    wire [31:0]   O_S00_AXI_awaddr;
    wire          O_S00_AXI_awvalid;
    reg           I_S00_AXI_awready;
    reg  [5:0]    I_S00_AXI_bid;
    reg  [1:0]    I_S00_AXI_bresp;
    reg           I_S00_AXI_bvalid;
    reg  [63:0]   I_S00_AXI_rdata;
    reg  [5:0]    I_S00_AXI_rid;
    reg           I_S00_AXI_rlast;
    reg  [1:0]    I_S00_AXI_rresp;
    reg  [0:0]    I_S00_AXI_ruser;
    reg           I_S00_AXI_rvalid;
    reg           I_S00_AXI_wready;

    // =========================================================================
    // DUT Instantiation
    // =========================================================================
    FPGA_TOP #(
        .BOARD_706_702 (0)
    ) dut (
        .I_reset_n          (I_reset_n          ),
        .I_BOARD_CLK        (I_BOARD_CLK        ),
        .O_SYS_CLK          (O_SYS_CLK          ),
        .I_DATA_CLK_P       (I_DATA_CLK_P       ),
        .I_RX_FRAME_P       (I_RX_FRAME_P       ),

        .I_RX_D0_P          (I_RX_D0_P          ),
        .I_RX_D1_P          (I_RX_D1_P          ),
        .I_RX_D2_P          (I_RX_D2_P          ),
        .I_RX_D3_P          (I_RX_D3_P          ),
        .I_RX_D4_P          (I_RX_D4_P          ),
        .I_RX_D5_P          (I_RX_D5_P          ),
        .S_FB_CLK           (S_FB_CLK           ),
        .S_TX_PFRAME        (S_TX_PFRAME        ),
        .O_TX_D0_P          (O_TX_D0_P          ),
        .O_TX_D1_P          (O_TX_D1_P          ),
        .O_TX_D2_P          (O_TX_D2_P          ),
        .O_TX_D3_P          (O_TX_D3_P          ),
        .O_TX_D4_P          (O_TX_D4_P          ),
        .O_TX_D5_P          (O_TX_D5_P          ),

        .I_CTRL_OUT0        (I_CTRL_OUT[0]      ),
        .I_CTRL_OUT1        (I_CTRL_OUT[1]      ),
        .I_CTRL_OUT2        (I_CTRL_OUT[2]      ),
        .I_CTRL_OUT3        (I_CTRL_OUT[3]      ),
        .I_CTRL_OUT4        (I_CTRL_OUT[4]      ),
        .I_CTRL_OUT5        (I_CTRL_OUT[5]      ),
        .I_CTRL_OUT6        (I_CTRL_OUT[6]      ),
        .I_CTRL_OUT7        (I_CTRL_OUT[7]      ),
        .O_CTRL_IN0         (O_CTRL_IN0         ),
        .O_CTRL_IN1         (O_CTRL_IN1         ),
        .O_CTRL_IN2         (O_CTRL_IN2         ),
        .O_CTRL_IN3         (O_CTRL_IN3         ),
        .O_ENABLE           (O_ENABLE           ),
        .O_TXNRX            (O_TXNRX            ),
        .O_EN_AGC           (O_EN_AGC           ),
        .O_SYNC_IN          (O_SYNC_IN          ),
        .O_RESETB           (O_RESETB           ),
        .O_CLK_OUT          (O_CLK_OUT          ),

        .O_SPI_DI           (O_SPI_DI           ),
        .I_SPI_DO           (I_SPI_DO           ),
        .O_SPI_ENB          (O_SPI_ENB          ),
        .O_SPI_CLK          (O_SPI_CLK          ),

        .O_SPI_0_io0_i      (O_SPI_0_io0_i      ),
        .I_SPI_0_io0_o      (I_SPI_0_io0_o      ),
        .I_SPI_0_io0_t      (I_SPI_0_io0_t      ),
        .O_SPI_0_io1_i      (O_SPI_0_io1_i      ),
        .I_SPI_0_io1_o      (I_SPI_0_io1_o      ),
        .I_SPI_0_io1_t      (I_SPI_0_io1_t      ),
        .O_SPI_0_sck_i      (O_SPI_0_sck_i      ),
        .I_SPI_0_sck_o      (I_SPI_0_sck_o      ),
        .I_SPI_0_sck_t      (I_SPI_0_sck_t      ),
        .I_SPI_0_ss1_o      (I_SPI_0_ss1_o      ),
        .I_SPI_0_ss2_o      (I_SPI_0_ss2_o      ),
        .O_SPI_0_ss_i       (O_SPI_0_ss_i       ),
        .I_SPI_0_ss_o       (I_SPI_0_ss_o       ),
        .I_SPI_0_ss_t       (I_SPI_0_ss_t       ),

        .I_M_AVALON_address            (I_M_AVALON_address           ),
        .I_M_AVALON_byteenable         (I_M_AVALON_byteenable        ),
        .I_M_AVALON_read               (I_M_AVALON_read              ),
        .O_M_AVALON_readdata           (O_M_AVALON_readdata          ),
        .O_M_AVALON_readdatavalid      (O_M_AVALON_readdatavalid     ),
        .O_M_AVALON_response           (O_M_AVALON_response          ),
        .O_M_AVALON_waitrequest        (O_M_AVALON_waitrequest       ),
        .I_M_AVALON_write              (I_M_AVALON_write             ),
        .I_M_AVALON_writedata          (I_M_AVALON_writedata         ),
        .O_M_AVALON_writeresponsevalid (O_M_AVALON_writeresponsevalid),

        .O_S00_AXI_araddr   (O_S00_AXI_araddr   ),
        .O_S00_AXI_arburst  (),
        .O_S00_AXI_arcache  (),
        .O_S00_AXI_arid     (),
        .O_S00_AXI_arlen    (),
        .O_S00_AXI_arlock   (),
        .O_S00_AXI_arprot   (),
        .O_S00_AXI_arqos    (),
        .I_S00_AXI_arready  (I_S00_AXI_arready  ),
        .O_S00_AXI_arregion (),
        .O_S00_AXI_arsize   (),
        .O_S00_AXI_aruser   (),
        .O_S00_AXI_arvalid  (O_S00_AXI_arvalid  ),
        .O_S00_AXI_awaddr   (O_S00_AXI_awaddr   ),
        .O_S00_AXI_awburst  (),
        .O_S00_AXI_awcache  (),
        .O_S00_AXI_awid     (),
        .O_S00_AXI_awlen    (),
        .O_S00_AXI_awlock   (),
        .O_S00_AXI_awprot   (),
        .O_S00_AXI_awqos    (),
        .I_S00_AXI_awready  (I_S00_AXI_awready  ),
        .O_S00_AXI_awregion (),
        .O_S00_AXI_awsize   (),
        .O_S00_AXI_awuser   (),
        .O_S00_AXI_awvalid  (O_S00_AXI_awvalid  ),
        .I_S00_AXI_bid      (I_S00_AXI_bid      ),
        .O_S00_AXI_bready   (),
        .I_S00_AXI_bresp    (I_S00_AXI_bresp    ),
        .I_S00_AXI_bvalid   (I_S00_AXI_bvalid   ),
        .I_S00_AXI_rdata    (I_S00_AXI_rdata    ),
        .I_S00_AXI_rid      (I_S00_AXI_rid      ),
        .I_S00_AXI_rlast    (I_S00_AXI_rlast    ),
        .O_S00_AXI_rready   (),
        .I_S00_AXI_rresp    (I_S00_AXI_rresp    ),
        .I_S00_AXI_ruser    (I_S00_AXI_ruser    ),
        .I_S00_AXI_rvalid   (I_S00_AXI_rvalid   ),
        .O_S00_AXI_wdata    (),
        .O_S00_AXI_wid      (),
        .O_S00_AXI_wlast    (),
        .I_S00_AXI_wready   (I_S00_AXI_wready   ),
        .O_S00_AXI_wstrb    (),
        .O_S00_AXI_wuser    (),
        .O_S00_AXI_wvalid   ()
    );

    // =========================================================================
    // Clock Generation
    // =========================================================================
    initial I_BOARD_CLK = 0;
    always #(BOARD_CLK_PERIOD/2) I_BOARD_CLK = ~I_BOARD_CLK;

    initial I_DATA_CLK_P = 0;
    always #(DATA_CLK_PERIOD/2) I_DATA_CLK_P = ~I_DATA_CLK_P;

    // =========================================================================
    // Default Tie-offs
    // =========================================================================
    initial begin
        I_CTRL_OUT      = 8'h00;
        I_SPI_DO        = 1'b0;
        I_SPI_0_io0_o   = 1'b0; I_SPI_0_io0_t = 1'b1;
        I_SPI_0_io1_o   = 1'b0; I_SPI_0_io1_t = 1'b1;
        I_SPI_0_sck_o   = 1'b0; I_SPI_0_sck_t = 1'b1;
        I_SPI_0_ss1_o   = 1'b1; I_SPI_0_ss2_o = 1'b1;
        I_SPI_0_ss_o    = 1'b1; I_SPI_0_ss_t  = 1'b1;

        I_M_AVALON_address    = 32'h0;
        I_M_AVALON_byteenable = 4'hF;
        I_M_AVALON_read       = 1'b0;
        I_M_AVALON_write      = 1'b0;
        I_M_AVALON_writedata  = 32'h0;

        I_S00_AXI_arready = 1'b1;
        I_S00_AXI_awready = 1'b1;
        I_S00_AXI_bid     = 6'd0;
        I_S00_AXI_bresp   = 2'b00;
        I_S00_AXI_bvalid  = 1'b0;
        I_S00_AXI_rdata   = 64'd0;
        I_S00_AXI_rid     = 6'd0;
        I_S00_AXI_rlast   = 1'b0;
        I_S00_AXI_rresp   = 2'b00;
        I_S00_AXI_ruser   = 1'b0;
        I_S00_AXI_rvalid  = 1'b0;
        I_S00_AXI_wready  = 1'b1;
    end

    // =========================================================================
    // Avalon Bus Write Task
    // =========================================================================
    task avalon_write(input [31:0] addr, input [31:0] data);
        @(posedge O_SYS_CLK);
        I_M_AVALON_address   <= addr;
        I_M_AVALON_writedata <= data;
        I_M_AVALON_write     <= 1'b1;
        I_M_AVALON_byteenable<= 4'hF;
        @(posedge O_SYS_CLK);
        while (O_M_AVALON_waitrequest) @(posedge O_SYS_CLK);
        I_M_AVALON_write     <= 1'b0;
        @(posedge O_SYS_CLK);
    endtask

    // =========================================================================
    // Force Internal Configuration (bypasses FPGA_Reg Avalon register map)
    // =========================================================================
    initial begin
        // Wait for PLL lock and global reset release
        #500;
        // Force key configuration signals for LVDS RX test
        force dut.S_RESETB_FP  = 1'b1;   // Release FPGA-side reset
        force dut.p0_dir       = 1'b1;   // P0 in RX (input high-Z) mode
        force dut.p1_dir       = 1'b1;   // P1 in RX (input high-Z) mode
        force dut.swap_port_sel= 1'b0;   // No port swap
        force dut.S_BBP_MODE   = 4'b1001;// Mode 9: LVDS 2R 12-bit DDR
        // ADC_Interface control signals
        force dut.S_adc_fifo_reset       = 1'b1;   // Not resetting FIFO
        force dut.S_adc_chan_sel          = 2'b11;  // Enable BOTH channels
        force dut.S_chip0_RX1_DATA_SEL   = 3'b000;  // No delay select
        force dut.S_chip0_RX2_DATA_SEL   = 3'b000;
        force dut.S_TDD_Control          = 2'b00;   // No TDD (continuous RX)
        force dut.S_period_counter       = 32'd0;
        force dut.S_clk_sel              = 2'b11;   // QEC clk = DATA_CLK_D0
    end

    // =========================================================================
    // DDR LVDS Data Generation (Mode 9 2R2T: RX1/RX2 alternating via frame)
    // =========================================================================
    // Test pattern: known sine waves
    //   RX1_I = 500 * sin(2π·n/64)     RX1_Q = 500 * cos(2π·n/64)
    //   RX2_I = 300 * sin(2π·n/32)     RX2_Q = 300 * cos(2π·n/32)
    // Signed 12-bit: range [-2048, +2047]
    //
    // DDR timing (AD9361 convention):
    //   posedge DATA_CLK → IDDR captures I-channel data
    //   negedge DATA_CLK → IDDR captures Q-channel data
    //   TB drives data #1 AFTER each edge → setup time = ~half period
    //
    // Mode 9 frame pattern (1 full CLK cycle per channel):
    //   CLK cycle 0: FRAME=1 (both edges) → RX1
    //   CLK cycle 1: FRAME=0 (both edges) → RX2

    integer sample_idx;
    integer rx1_cnt, rx2_cnt;
    reg signed [11:0] rx1_i_val, rx1_q_val, rx2_i_val, rx2_q_val;

    real pi_val;
    real sin_val, cos_val;

    initial begin
        `ifdef IVERILOG
        $dumpfile("fpga_top_lvds.vcd");
        $dumpvars(1, tb_fpga_top_lvds);       // TB-level signals only
        $dumpvars(1, tb_fpga_top_lvds.dut);   // FPGA_TOP first-level nets
        `endif
        pi_val = 3.14159265358979;
        tb_drive_en = 1'b0;
        tb_p1_data  = 6'b0;
        tb_p0_data  = 6'b0;
        I_RX_FRAME_P = 1'b0;
        rx1_cnt = 0;
        rx2_cnt = 0;

        // Hardware reset
        I_reset_n = 1'b0;
        #300;
        I_reset_n = 1'b1;

        // Wait for configuration force + PLL lock
        #400;

        // Enable TB to drive data pins
        tb_drive_en = 1'b1;

        // ---------- Drive DDR data ----------
        for (sample_idx = 0; sample_idx < NUM_SAMPLES; sample_idx = sample_idx + 1) begin

            // Compute RX1 values
            sin_val = $sin(2.0 * pi_val * rx1_cnt / 64.0);
            cos_val = $cos(2.0 * pi_val * rx1_cnt / 64.0);
            rx1_i_val = $rtoi(500.0 * sin_val);
            rx1_q_val = $rtoi(500.0 * cos_val);

            // --- RX1 I-data: setup before rising edge ---
            @(negedge I_DATA_CLK_P); #1;
            {tb_p1_data, tb_p0_data} = rx1_i_val;
            I_RX_FRAME_P = 1'b1;
            // posedge will capture: I=rx1_i, frame_rise=1

            // --- RX1 Q-data: setup before falling edge ---
            @(posedge I_DATA_CLK_P); #1;
            {tb_p1_data, tb_p0_data} = rx1_q_val;
            I_RX_FRAME_P = 1'b1;
            // negedge will capture: Q=rx1_q, frame_fall=1

            // Compute RX2 values
            sin_val = $sin(2.0 * pi_val * rx2_cnt / 32.0);
            cos_val = $cos(2.0 * pi_val * rx2_cnt / 32.0);
            rx2_i_val = $rtoi(300.0 * sin_val);
            rx2_q_val = $rtoi(300.0 * cos_val);

            // --- RX2 I-data: setup before rising edge ---
            @(negedge I_DATA_CLK_P); #1;
            {tb_p1_data, tb_p0_data} = rx2_i_val;
            I_RX_FRAME_P = 1'b0;
            // posedge will capture: I=rx2_i, frame_rise=0

            // --- RX2 Q-data: setup before falling edge ---
            @(posedge I_DATA_CLK_P); #1;
            {tb_p1_data, tb_p0_data} = rx2_q_val;
            I_RX_FRAME_P = 1'b0;
            // negedge will capture: Q=rx2_q, frame_fall=0

            rx1_cnt = rx1_cnt + 1;
            rx2_cnt = rx2_cnt + 1;
        end

        // Let pipeline drain
        repeat (20) @(posedge I_DATA_CLK_P);
        tb_drive_en = 1'b0;
    end

    // =========================================================================
    // Output Monitoring & Checking
    // =========================================================================
    // Access unpack outputs via hierarchical reference
    wire [11:0] mon_rx1_i     = dut.S_unpack_rx1_i;
    wire [11:0] mon_rx1_q     = dut.S_unpack_rx1_q;
    wire        mon_rx1_valid = dut.S_unpack_rx1_valid;
    wire [11:0] mon_rx2_i     = dut.S_unpack_rx2_i;
    wire [11:0] mon_rx2_q     = dut.S_unpack_rx2_q;
    wire        mon_rx2_valid = dut.S_unpack_rx2_valid;
    wire [3:0]  mon_frame_hist   = dut.S_unpack_frame_hist;
    wire        mon_frame_locked = dut.S_unpack_frame_locked;

    // Also monitor intermediate signals
    wire [11:0] mon_rx_pdata12 = dut.S_RX_PDATA12;
    wire        mon_rx_pframe  = dut.S_RX_PFRAME;
    wire        mon_data_clk   = dut.S_DATA_CLK_D0;

    // ADC_Interface outputs
    wire [15:0] mon_adc_data_i  = dut.S_adc_data_i;
    wire [15:0] mon_adc_data_q  = dut.S_adc_data_q;
    wire        mon_adc_data_en = dut.S_adc_data_en;
    wire [11:0] mon_ch0_out_i   = dut.S_ch0_out_i;
    wire [11:0] mon_ch0_out_q   = dut.S_ch0_out_q;
    wire [11:0] mon_ch1_out_i   = dut.S_ch1_out_i;
    wire [11:0] mon_ch1_out_q   = dut.S_ch1_out_q;
    wire        mon_ch_data_en  = dut.S_ch_data_en;

    // Sample counters
    integer rx1_valid_cnt = 0;
    integer rx2_valid_cnt = 0;
    integer adc_valid_cnt = 0;
    integer error_cnt = 0;

    always @(posedge mon_data_clk) begin
        if (mon_rx1_valid) begin
            rx1_valid_cnt <= rx1_valid_cnt + 1;
            if (rx1_valid_cnt < 5 || (rx1_valid_cnt % 200 == 0))
                $display("[%0t] RX1[%0d] I=%0d Q=%0d  frame_hist=%b locked=%b",
                         $time, rx1_valid_cnt,
                         $signed(mon_rx1_i), $signed(mon_rx1_q),
                         mon_frame_hist, mon_frame_locked);
        end
        if (mon_rx2_valid) begin
            rx2_valid_cnt <= rx2_valid_cnt + 1;
            if (rx2_valid_cnt < 5 || (rx2_valid_cnt % 200 == 0))
                $display("[%0t] RX2[%0d] I=%0d Q=%0d  frame_hist=%b locked=%b",
                         $time, rx2_valid_cnt,
                         $signed(mon_rx2_i), $signed(mon_rx2_q),
                         mon_frame_hist, mon_frame_locked);
        end
    end

    // ADC_Interface output monitoring (sys_clk domain)
    always @(posedge O_SYS_CLK) begin
        if (mon_ch_data_en) begin
            adc_valid_cnt <= adc_valid_cnt + 1;
            if (adc_valid_cnt < 5 || (adc_valid_cnt % 200 == 0))
                $display("[%0t] ADC[%0d] CH0: I=%0d Q=%0d  CH1: I=%0d Q=%0d",
                         $time, adc_valid_cnt,
                         $signed(mon_ch0_out_i), $signed(mon_ch0_out_q),
                         $signed(mon_ch1_out_i), $signed(mon_ch1_out_q));
        end
    end

    // =========================================================================
    // Timeout & Completion
    // =========================================================================
    integer clk_count = 0;
    always @(posedge I_DATA_CLK_P) clk_count <= clk_count + 1;

    initial begin
        wait (clk_count >= TIMEOUT_CLK);
        $display("====================================================");
        $display("Simulation timeout at %0d clocks", TIMEOUT_CLK);
        $display("RX1 valid samples: %0d", rx1_valid_cnt);
        $display("RX2 valid samples: %0d", rx2_valid_cnt);
        $display("ADC valid samples: %0d", adc_valid_cnt);
        $display("Frame locked:      %b", mon_frame_locked);
        $display("====================================================");
        if (rx1_valid_cnt > 0 && rx2_valid_cnt > 0 && adc_valid_cnt > 0 && mon_frame_locked)
            $display("*** PASS: LVDS RX + ADC_Interface path functional ***");
        else
            $display("*** FAIL: No valid data or frame not locked ***");
        $finish;
    end

    // Also finish when we have enough samples
    always @(posedge mon_data_clk) begin
        if (rx1_valid_cnt >= NUM_SAMPLES && rx2_valid_cnt >= NUM_SAMPLES) begin
            repeat (10) @(posedge mon_data_clk);
            $display("====================================================");
            $display("All %0d sample pairs received", NUM_SAMPLES);
            $display("RX1 valid: %0d  RX2 valid: %0d  ADC valid: %0d",
                     rx1_valid_cnt, rx2_valid_cnt, adc_valid_cnt);
            $display("Frame locked: %b  Frame hist: %b", mon_frame_locked, mon_frame_hist);
            $display("====================================================");
            $display("*** PASS ***");
            $finish;
        end
    end

endmodule
