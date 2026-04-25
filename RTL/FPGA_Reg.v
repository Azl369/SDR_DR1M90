`timescale 1ns / 1ps
`define ANLOGIC_DR1 1
module FPGA_Reg
    #(
        parameter   CMOS_LVDS   =  0
    )
    (
input              I_reset_n                     ,
input              I_sys_clk                     ,

input    [31:0]    I_M_AVALON_address            ,
input    [3:0]     I_M_AVALON_byteenable         ,
input              I_M_AVALON_read               ,
output   [31:0]    O_M_AVALON_readdata           ,
output  reg        O_M_AVALON_readdatavalid      ,
output   [1:0]     O_M_AVALON_response           ,
output             O_M_AVALON_waitrequest        ,
input              I_M_AVALON_write              ,
input    [31:0]    I_M_AVALON_writedata          ,
output  reg        O_M_AVALON_writeresponsevalid ,

//output reg [31:0]  O_AXI_S0_address              ,
//output reg [10:0]  O_AXI_S0_burstcount           ,
//output reg         O_AXI_S0_read                 ,
//input      [31:0]  I_AXI_S0_readdata             ,
//input              I_AXI_S0_readdatavalid        ,
//output reg         O_AXI_S0_write                ,
//output reg [31:0]  O_AXI_S0_writedata            ,

output reg [31:0]  O_HP0_Address_Base            ,     
output reg [31:0]  O_HP0_Address_Base1           ,     
output reg [ 7:0]  O_HP0_BURST_LEN               ,
output reg [31:0]  O_HP0_WR_LEN                  ,
output reg [31:0]  O_HP0_WR_LEN1                 ,

output             O_MM_wr_pulse                 ,
output             O_MM_rd_pulse                 ,
output     [31:0]  O_MM_address                  ,
output     [31:0]  O_MM_write_data               ,
input      [31:0]  I_MM_read_data1               ,
input      [31:0]  I_MM_read_data2               ,
input      [31:0]  I_MM_read_data3               ,

output  reg        O_RESETB_AD                   ,
output  reg        O_RESETB_FPGA                 ,
output  reg        O_RESETB_QEC                  ,
output  reg        O_RESETB_TRACK                ,

output  reg [ 7:0] O_AD_PIN_CTRL                 ,
output  reg [ 1:0] O_PLL_CTRL                    ,//not used
input       [ 7:0] I_CTRL_OUT                    ,
output  reg        O_burst_rx_control            ,
output  reg [ 2:0] O_prbs_start                  ,
input              I_prbs_error1                 ,
input       [31:0] I_prbs_error_counter1         ,
input              I_prbs_error2                 ,
input       [ 1:0] I_ch0_check_status            ,
input       [16:0] I_ch0_matched_counter         ,
input       [ 1:0] I_ch1_check_status            ,
input       [16:0] I_ch1_matched_counter         ,
input              I_prbs_error3                 ,
input       [31:0] I_prbs_error_counter3         ,
input       [31:0] I_dataclk_1ms_cnt             ,
input              I_fifo64_overflow             ,
input       [ 7:0] I_rd_data_count               ,
input       [ 7:0] I_wr_data_count               ,
input       [10:0] I_fifo64_data_rx_count        ,
input       [10:0] I_fifo64_data_tx_count        ,
output  reg [ 3:0] O_adc_control                 ,

output  reg [ 2:0] O_chip0_RX1_DATA_SEL          ,
output  reg [ 2:0] O_chip0_RX2_DATA_SEL          ,
output  reg [13:0] O_reg_fft_cnt          ,
input       [31:0] I_A_ch0_ch1_phase_diff          ,
output  reg        O_lvds_cap_rst_n               ,
output  reg        O_lvds_cap_en                  ,
output  reg        O_lvds_cap_clr                 ,
output  reg [11:0] O_lvds_cap_rd_addr             ,
input       [31:0] I_lvds_cap_status              ,
input       [31:0] I_lvds_cap_data                ,

output  reg [ 3:0] O_dac_control                 ,
output  reg        O_rx_fir_bypsss               ,
output  reg [ 1:0] O_CLK_EDGE_SEL                ,
output  reg        O_dac_source                  ,
output  reg [ 3:0] O_BBP_MODE                    ,
output  reg [ 1:0] O_adc_chan_sel                ,
output  reg [ 1:0] O_dac_chan_sel                ,
output  reg        O_adc_fifo_reset              ,
output  reg [ 1:0] O_rxdata2txbuff_en            ,
output  reg [ 1:0] O_trig_restart                ,
//output  reg [31:0] O_tx_bram_throd               ,
output  reg        O_tx_fir_bypsss               ,
output  reg        O_txfir_sel                   ,
output  reg        O_FB_CLK_EN                   ,
output  reg        O_TX_FRAME_EN                 ,
output  reg [15:0] O_prbs_seq_Q_key              ,

output  reg [ 1: 0] O_clk_sel      ,   
//output  reg         O_wait_to_alert               ,
//output  reg         O_ch0_cfg_dc_tracking_ena      ,   
//output  reg [ 1: 0] O_ch0_cfg_acc_num              , 
//output  reg [ 7: 0] O_ch0_cfg_fast_settle_num      , 
//output  reg [ 3: 0] O_ch0_cfg_fast_settle_coeff    , 
//output  reg [ 3: 0] O_ch0_cfg_slow_settle_coeff    , 
//output  reg         O_ch0_cfg_read_dc_result       , 
//input       [13: 0] I_ch0_rpt_dc_result_i          , 
//input       [13: 0] I_ch0_rpt_dc_result_q          , 
//input               I_ch0_rpt_dc_tracking_state    , 
//output  reg [ 7: 0] O_ch0_cfg_slow_settle_num      , 
//output  reg         O_ch0_dc_fast_slow_restart_en  , 
//output  reg [15: 0] O_ch0_dc_i_th                  , 
//output  reg [15: 0] O_ch0_dc_q_th                  , 
//output  reg [ 7: 0] O_ch0_vio_cnt_th               , 
//input       [ 7: 0] I_ch0_vio_cnt_rpt              , 
//
//output  reg         O_ch1_cfg_dc_tracking_ena      ,   
//output  reg [ 1: 0] O_ch1_cfg_acc_num              , 
//output  reg [ 7: 0] O_ch1_cfg_fast_settle_num      , 
//output  reg [ 3: 0] O_ch1_cfg_fast_settle_coeff    , 
//output  reg [ 3: 0] O_ch1_cfg_slow_settle_coeff    , 
//output  reg         O_ch1_cfg_read_dc_result       , 
//input       [13: 0] I_ch1_rpt_dc_result_i          , 
//input       [13: 0] I_ch1_rpt_dc_result_q          , 
//input               I_ch1_rpt_dc_tracking_state    , 
//output  reg [ 7: 0] O_ch1_cfg_slow_settle_num      , 
//output  reg         O_ch1_dc_fast_slow_restart_en  , 
//output  reg [15: 0] O_ch1_dc_i_th                  , 
//output  reg [15: 0] O_ch1_dc_q_th                  , 
//output  reg [ 7: 0] O_ch1_vio_cnt_th               , 
//input       [ 7: 0] I_ch1_vio_cnt_rpt              , 
//
//output  reg         O_start_p                       , 
//output  reg [15: 0] O_phase_det_len                 , 
//output  reg [11: 0] O_cos_k                         , 
//output  reg [11: 0] O_sin_k                         , 
//input               I_phase_det_finish              , 
//input       [23: 0] I_ch0_res_i                     , 
//input       [23: 0] I_ch0_res_q                     , 
//input       [23: 0] I_ch1_res_i                     , 
//input       [23: 0] I_ch1_res_q                     , 
//
//output  reg [ 0:0 ] O_ch0_cfg_qec_est_ena             ,
//output  reg [ 7:0 ] O_ch0_cfg_qec_est_tdd_delay       ,
//output  reg [ 3:0 ] O_ch0_cfg_qec_est_accu_num        ,
//output  reg [ 0:0 ] O_ch0_cfg_qec_est_dc_mode         ,
//output  reg [ 1:0 ] O_ch0_cfg_qec_est_dc_len          ,
//output  reg [ 0:0 ] O_ch0_cfg_qec_est_gain_delay_mode ,
//output  reg [ 6:0 ] O_ch0_cfg_qec_est_gain_delay_len  ,
//output  reg [ 1:0 ] O_ch0_cfg_qec_info_select         ,
//input       [ 0:0 ] I_ch0_rpt_qec_flg_est_valid       ,
//input       [ 0:0 ] I_ch0_rpt_qec_flg_gain_chg        ,
//input       [ 0:0 ] I_ch0_rpt_qec_flg_tdd             ,
//input       [15:0 ] I_ch0_rpt_qec_mag_ratio           ,
//input       [15:0 ] I_ch0_rpt_qec_ph_error            ,
//input       [ 3:0 ] I_ch0_rpt_qec_dc_remain_i         ,
//input       [ 3:0 ] I_ch0_rpt_qec_dc_remain_q         ,
//input       [35:0 ] I_ch0_rpt_qec_info                ,
//input       [ 3:0 ] I_ch0_rpt_qec_power_num           ,
//
//output  reg [ 0:0 ] O_ch1_cfg_qec_est_ena             ,
//output  reg [ 7:0 ] O_ch1_cfg_qec_est_tdd_delay       ,
//output  reg [ 3:0 ] O_ch1_cfg_qec_est_accu_num        ,
//output  reg [ 0:0 ] O_ch1_cfg_qec_est_dc_mode         ,
//output  reg [ 1:0 ] O_ch1_cfg_qec_est_dc_len          ,
//output  reg [ 0:0 ] O_ch1_cfg_qec_est_gain_delay_mode ,
//output  reg [ 6:0 ] O_ch1_cfg_qec_est_gain_delay_len  ,
//output  reg [ 1:0 ] O_ch1_cfg_qec_info_select         ,
//input       [ 0:0 ] I_ch1_rpt_qec_flg_est_valid       ,
//input       [ 0:0 ] I_ch1_rpt_qec_flg_gain_chg        ,
//input       [ 0:0 ] I_ch1_rpt_qec_flg_tdd             ,
//input       [15:0 ] I_ch1_rpt_qec_mag_ratio           ,
//input       [15:0 ] I_ch1_rpt_qec_ph_error            ,
//input       [ 3:0 ] I_ch1_rpt_qec_dc_remain_i         ,
//input       [ 3:0 ] I_ch1_rpt_qec_dc_remain_q         ,
//input       [35:0 ] I_ch1_rpt_qec_info                ,
//input       [ 3:0 ] I_ch1_rpt_qec_power_num           ,

output  reg [ 1:0] O_TDD_Control                 ,
output  reg [31:0] O_period_counter              ,

output  reg [31:0] O_TXNRX_R_counter1            ,
output  reg [31:0] O_TXNRX_R_counter2            ,
output  reg [31:0] O_TXNRX_R_counter3            ,
output  reg [31:0] O_TXNRX_R_counter4            ,
output  reg [31:0] O_TXNRX_R_counter5            ,
output  reg [31:0] O_TXNRX_R_counter6            ,
output  reg [31:0] O_TXNRX_R_counter7            ,
output  reg [31:0] O_TXNRX_R_counter8            ,
output  reg [31:0] O_TXNRX_F_counter1            ,
output  reg [31:0] O_TXNRX_F_counter2            ,
output  reg [31:0] O_TXNRX_F_counter3            ,
output  reg [31:0] O_TXNRX_F_counter4            ,
output  reg [31:0] O_TXNRX_F_counter5            ,
output  reg [31:0] O_TXNRX_F_counter6            ,
output  reg [31:0] O_TXNRX_F_counter7            ,
output  reg [31:0] O_TXNRX_F_counter8            ,

output  reg [31:0] O_ENABLE_R_counter1           ,
output  reg [31:0] O_ENABLE_R_counter2           ,
output  reg [31:0] O_ENABLE_R_counter3           ,
output  reg [31:0] O_ENABLE_R_counter4           ,
output  reg [31:0] O_ENABLE_R_counter5           ,
output  reg [31:0] O_ENABLE_R_counter6           ,
output  reg [31:0] O_ENABLE_R_counter7           ,
output  reg [31:0] O_ENABLE_R_counter8           ,
output  reg [31:0] O_ENABLE_F_counter1           ,
output  reg [31:0] O_ENABLE_F_counter2           ,
output  reg [31:0] O_ENABLE_F_counter3           ,
output  reg [31:0] O_ENABLE_F_counter4           ,
output  reg [31:0] O_ENABLE_F_counter5           ,
output  reg [31:0] O_ENABLE_F_counter6           ,
output  reg [31:0] O_ENABLE_F_counter7           ,
output  reg [31:0] O_ENABLE_F_counter8           ,

output  reg        O_SPI_EN                      ,
output  reg        O_SPI_CLK                     ,
output  reg        O_SPI_MOSI                    ,
input              I_SPI_MISO                    ,
output  reg [2 :0] O_SPI_SEL                     ,

output  reg [4 :0] O_CNTVALUEIN1                 ,
input       [4 :0] I_CNTVALUEOUT1                ,
output  reg [4 :0] O_CNTVALUEIN2                 ,
input       [4 :0] I_CNTVALUEOUT2                ,
input       [8 :0] I_burst_state                 ,
input              I_TXNRX                       ,
output reg o_rx_to_wait                          ,    //djy
output reg o_wait_to_rx                          ,    //djy
output  p0_dir                                   ,    //djy
output  p1_dir                                   ,     //djy
output reg swap_port_sel
    );

    assign O_M_AVALON_response    = 2'b0;
    assign O_M_AVALON_waitrequest = 1'b0;


    reg   [7:0]     S_reset_cnt      ;
    wire            S_reset_n        ;
    reg   [9:0]     S_reset_counter  ;
    reg             S_reset_flag     ;    
    wire            S_MM_wr_pulse    ;
    wire            S_MM_rd_pulse    ;
    wire  [31:0]    S_MM_address     ;
    wire  [31:0]    S_MM_write_data  ;
    reg             S_MM_wr_pulse_r  ;
    reg             S_MM_rd_pulse_r  ;
    reg   [31:0]    S_MM_address_r   ;
    reg   [31:0]    S_MM_write_data_r;
    reg   [31:0]    S_MM_read_data   ;
    reg   [31:0]    S_MM_read_data0  ;
    reg   [31:0]    S_MM_read_data1  ;
    reg   [31:0]    S_MM_read_data2  ;
    reg   [31:0]    S_MM_read_data3  ;
    reg   [31:0]    S_lvds_cap_ctrl  ;

    wire            S_address_select0;
    wire            S_address_select1;
    wire            S_address_select2;
    wire            S_address_select3;
    wire            S_address_select4;
    wire            S_address_select5;
    wire            S_local_space_select;
    reg   [15:0]    S_spi_div_tmp    ;
    reg   [15:0]    S_spi_div        ;
    
    reg                 S_fifo_wr_en  ;
    reg    [23:0]       S_fifo_wr_data  ;
    wire   [23:0]       S_fifo_rd_data  ;    
    wire                S_fifo_rd_en ;
wire                S_fifo_full ;
    wire                S_fifo_empty ;
wire   [17:0]       S_fifo_data_count  ;


    // One-stage pipeline on Avalon inputs to reduce high-fanout routing pressure.
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            S_MM_wr_pulse_r   <= 1'b0;
            S_MM_rd_pulse_r   <= 1'b0;
            S_MM_address_r    <= 32'b0;
            S_MM_write_data_r <= 32'b0;
        end
        else
        begin
            S_MM_wr_pulse_r   <= I_M_AVALON_write;
            S_MM_rd_pulse_r   <= I_M_AVALON_read;
            S_MM_address_r    <= I_M_AVALON_address;
            S_MM_write_data_r <= I_M_AVALON_writedata;
        end
    end

    assign   S_MM_wr_pulse       = S_MM_wr_pulse_r     ;
    assign   S_MM_rd_pulse       = S_MM_rd_pulse_r     ;
    assign   S_MM_address        = S_MM_address_r      ;
    assign   S_MM_write_data     = S_MM_write_data_r   ;
    assign   O_M_AVALON_readdata = S_MM_read_data      ;

    assign   O_MM_wr_pulse       = S_MM_wr_pulse       ;
    assign   O_MM_rd_pulse       = S_MM_rd_pulse       ;
    assign   O_MM_address        = S_MM_address        ;
    assign   O_MM_write_data     = S_MM_write_data     ;

    // Compatibility:
    // Some Avalon masters pass absolute addresses (0x8000_xxxx),
    // others pass local offsets (0x0000_xxxx).
    assign   S_local_space_select = (S_MM_address[31:16] == 16'h8000) |
                                    (S_MM_address[31:16] == 16'h0000);

    assign   S_address_select0   = S_local_space_select & (S_MM_address[11:8]  == 4'b0000) ;  //FPGA_Reg
    //assign   S_address_select1   = I_M_AVALON_address[31:16] == 16'b0100_0000_0100_0000           ;  //RX_BRAM
    assign   S_address_select1   = S_local_space_select & (S_MM_address[11:8]  == 4'b0010) ;  //dc tracking
    assign   S_address_select2   = S_local_space_select & (S_MM_address[11:8] == 4'b0011)  ;  //TX_BRAM ctrl
    //assign   S_address_select3   = I_M_AVALON_address[31:16] == 16'b0100_0000_0100_0001           ;  //Filter_Reg
    assign   S_address_select3   = S_local_space_select & (S_MM_address[11:8]  == 4'b0001) ;  //FPGA_Reg

    // ERAM mapped windows:
    // RX_ERAM: 0x8010_0000 ~ 0x8010_FFFF
    // TX_ERAM: 0x8020_0000 ~ 0x803F_FFFF
    assign   S_address_select4   = S_MM_address[31:16] == 16'h8010;
    assign   S_address_select5   = S_MM_address[31:21] == 11'b1000_0000_001;

    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
            S_reset_cnt <= 8'b0;
        else if(S_reset_cnt == 8'hff)
            S_reset_cnt <= 8'hff;
        else
            S_reset_cnt <= S_reset_cnt + 8'b1;
    end
 `ifdef ANLOGIC_DR1   
         DR1_LOGIC_BUFG BUFG_RESET_N (
          .o(S_reset_n), // 1-bit output: Clock output
          .i(S_reset_cnt[7])  // 1-bit input: Clock input
       );
 
 `else
        BUFG BUFG_RESET_N (
          .O(S_reset_n), // 1-bit output: Clock output
          .I(S_reset_cnt[7])  // 1-bit input: Clock input
       );
 `endif   
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_reset_counter <= 10'b0;
        else if(S_reset_counter == 10'd1000)
            S_reset_counter <= 10'd1000;
        else
            S_reset_counter <= S_reset_counter + 1'b1;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_reset_flag <= 1'b0;
        else if(S_reset_counter == 10'd800)
            S_reset_flag <= 1'b1;
        else
            S_reset_flag <= 1'b0;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_M_AVALON_writeresponsevalid <= 1'b0;
        else
            O_M_AVALON_writeresponsevalid <= S_MM_wr_pulse;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_M_AVALON_readdatavalid <= 1'b0;
        else
            O_M_AVALON_readdatavalid <= S_MM_rd_pulse;
    end


    reg    [31:0]          S_REG_TEST0;


generate
if(CMOS_LVDS == 0)
begin : CMOS_0125A
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_REG_TEST0 <= 32'h0125A001;       
        //else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h04) & S_address_select0)
        //    S_REG_TEST0 <= S_MM_write_data[31:0];
        else
            S_REG_TEST0 <= S_REG_TEST0;
    end
end
else if(CMOS_LVDS == 1)
begin : CMOS_67
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_REG_TEST0 <= 32'h00670001;       
        //else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h04) & S_address_select0)
        //    S_REG_TEST0 <= S_MM_write_data[31:0];
        else
            S_REG_TEST0 <= S_REG_TEST0;
    end
end
else if(CMOS_LVDS == 2)
begin : LVDS_3489
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_REG_TEST0 <= 32'h34890001;      
        //else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h04) & S_address_select0)
        //    S_REG_TEST0 <= S_MM_write_data[31:0];
        else
            S_REG_TEST0 <= S_REG_TEST0;
    end
end
else// if(CMOS_LVDS == 4)
begin : CMOS_BC
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_REG_TEST0 <= 32'h00BC0001;      
        //else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h04) & S_address_select0)
        //    S_REG_TEST0 <= S_MM_write_data[31:0];
        else
            S_REG_TEST0 <= S_REG_TEST0;
    end
end
endgenerate

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            O_RESETB_AD    <= 1'b0;
            O_RESETB_FPGA  <= 1'b0;
            O_RESETB_QEC   <= 1'b0;
            O_RESETB_TRACK <= 1'b0;
        end
        else if(S_reset_flag)
        begin
            O_RESETB_AD    <= 1'b1;
            O_RESETB_FPGA  <= 1'b1;
            O_RESETB_QEC   <= 1'b1;
            O_RESETB_TRACK <= 1'b1;
        end
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h08) & S_address_select0)
        begin
            O_RESETB_AD    <= S_MM_write_data[0];
            O_RESETB_FPGA  <= S_MM_write_data[1];
            O_RESETB_QEC   <= S_MM_write_data[2];
            //O_RESETB_TRACK <= S_MM_write_data[3];
        end
        else
        begin
            O_RESETB_AD    <= O_RESETB_AD  ;
            O_RESETB_FPGA  <= O_RESETB_FPGA;
            O_RESETB_QEC   <= O_RESETB_QEC ;
            O_RESETB_TRACK <= O_RESETB_TRACK ;
        end
    end


    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            O_AD_PIN_CTRL <= 8'b0;
            O_PLL_CTRL    <= 2'b0;
        end
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h0C) & S_address_select0)
        begin
            O_AD_PIN_CTRL <= S_MM_write_data[7:0] ;
            O_PLL_CTRL    <= S_MM_write_data[17:16];
        end
        else
        begin
            O_AD_PIN_CTRL <= O_AD_PIN_CTRL;
            O_PLL_CTRL    <= O_PLL_CTRL   ;
        end
    end


    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_burst_rx_control <= 1'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h10) & S_address_select0)
            O_burst_rx_control <= S_MM_write_data[3];
        else
            O_burst_rx_control <= O_burst_rx_control;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_prbs_start <= 3'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h10) & S_address_select0)
            O_prbs_start <= S_MM_write_data[2:0];
        else
            O_prbs_start <= O_prbs_start;
    end

    //reg   [7:0]    S_rd_data_count_max;
    //reg   [7:0]    S_rd_data_count_min;
    //reg   [7:0]    S_wr_data_count_max;
    //reg   [7:0]    S_wr_data_count_min;
    //
    //always @(posedge I_sys_clk or negedge S_reset_n)
    //begin
    //    if(~S_reset_n)
    //        S_rd_data_count_max <= 8'd0;
    //    else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h24) & S_address_select0)
    //        S_rd_data_count_max <= 8'd0;
    //    else if(S_rd_data_count_max <= I_rd_data_count)
    //        S_rd_data_count_max <= I_rd_data_count;
    //    else
    //        S_rd_data_count_max <= S_rd_data_count_max;
    //end
    //always @(posedge I_sys_clk or negedge S_reset_n)
    //begin
    //    if(~S_reset_n)
    //        S_rd_data_count_min <= 8'hff;
    //    else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h24) & S_address_select0)
    //        S_rd_data_count_min <= 8'hff;
    //    else if(S_rd_data_count_min >= I_rd_data_count)
    //        S_rd_data_count_min <= I_rd_data_count;
    //    else
    //        S_rd_data_count_min <= S_rd_data_count_min;
    //end
    //
    //always @(posedge I_sys_clk or negedge S_reset_n)
    //begin
    //    if(~S_reset_n)
    //        S_wr_data_count_max <= 8'd0;
    //    else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h28) & S_address_select0)
    //        S_wr_data_count_max <= 8'd0;
    //    else if(S_wr_data_count_max <= I_wr_data_count)
    //        S_wr_data_count_max <= I_wr_data_count;
    //    else
    //        S_wr_data_count_max <= S_wr_data_count_max;
    //end
    //always @(posedge I_sys_clk or negedge S_reset_n)
    //begin
    //    if(~S_reset_n)
    //        S_wr_data_count_min <= 8'hff;
    //    else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h28) & S_address_select0)
    //        S_wr_data_count_min <= 8'hff;
    //    else if(S_wr_data_count_min >= I_wr_data_count)
    //        S_wr_data_count_min <= I_wr_data_count;
    //    else
    //        S_wr_data_count_min <= S_wr_data_count_min;
    //end


    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_CNTVALUEIN1 <= 5'd0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h2C) & S_address_select0)
            O_CNTVALUEIN1 <= S_MM_write_data[4:0];
        else
            O_CNTVALUEIN1 <= O_CNTVALUEIN1;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            O_lvds_cap_rst_n   <= 1'b0;
            O_lvds_cap_en      <= 1'b0;
            O_lvds_cap_clr     <= 1'b0;
            O_lvds_cap_rd_addr <= 12'd0;
        end
        else
        begin
            O_lvds_cap_clr <= 1'b0;
            if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h24) & S_address_select0)
            begin
                O_lvds_cap_rst_n <= S_MM_write_data[0];
                O_lvds_cap_en    <= S_MM_write_data[1];
                O_lvds_cap_clr   <= S_MM_write_data[2];
            end
            if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h28) & S_address_select0)
            begin
                O_lvds_cap_rd_addr <= S_MM_write_data[11:0];
            end
        end
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_lvds_cap_ctrl <= 32'h0;
        else
            S_lvds_cap_ctrl <= {29'd0,O_lvds_cap_clr,O_lvds_cap_en,O_lvds_cap_rst_n};
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_CNTVALUEIN2 <= 5'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hD4) & S_address_select0)
            O_CNTVALUEIN2 <= S_MM_write_data[4:0];
        else
            O_CNTVALUEIN2 <= O_CNTVALUEIN2;
    end



    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_adc_control <= 4'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h30) & S_address_select0)
            O_adc_control <= S_MM_write_data[3:0];
        else
            O_adc_control <= O_adc_control;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n) begin
            O_chip0_RX1_DATA_SEL <= 3'd3;
            O_chip0_RX2_DATA_SEL <= 3'd3;
        end else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hC0) & S_address_select0) begin
            O_chip0_RX1_DATA_SEL <= S_MM_write_data[2:0];
            O_chip0_RX2_DATA_SEL <= S_MM_write_data[6:4];
        end else begin
            O_chip0_RX1_DATA_SEL <= O_chip0_RX1_DATA_SEL;
            O_chip0_RX2_DATA_SEL <= O_chip0_RX2_DATA_SEL;
        end    
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            O_dac_control      <= 4'b0000;
            O_rx_fir_bypsss    <= 1'b1;
            O_tx_fir_bypsss    <= 1'b1;
            O_rxdata2txbuff_en <= 2'b0;
            O_FB_CLK_EN        <= 1'b1;
            O_txfir_sel        <= 1'b0;
            O_TX_FRAME_EN      <= 1'b1;
        end
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h34) & S_address_select0)
        begin
            O_dac_control      <= S_MM_write_data[3:0];
            //O_rx_fir_bypsss    <= S_MM_write_data[4]  ;
            //O_tx_fir_bypsss    <= S_MM_write_data[5]  ;
            O_rxdata2txbuff_en <= S_MM_write_data[7:6];
            O_FB_CLK_EN        <= S_MM_write_data[8]  ;
            O_txfir_sel        <= S_MM_write_data[9]  ;
            O_TX_FRAME_EN      <= S_MM_write_data[10] ;
        end
        else
        begin
            O_dac_control      <= O_dac_control     ;
            O_rx_fir_bypsss    <= O_rx_fir_bypsss   ;
            O_tx_fir_bypsss    <= O_tx_fir_bypsss   ;
            O_rxdata2txbuff_en <= O_rxdata2txbuff_en;
            O_FB_CLK_EN        <= O_FB_CLK_EN       ;
            O_txfir_sel        <= O_txfir_sel       ;
            O_TX_FRAME_EN      <= O_TX_FRAME_EN     ;
        end
    end




    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            O_CLK_EDGE_SEL <= 2'b00;
            O_dac_source   <= 1'b0;
        end
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h38) & S_address_select0)
        begin
            O_CLK_EDGE_SEL <= S_MM_write_data[1:0];
            O_dac_source   <= S_MM_write_data[2];
        end
        else
        begin
            O_CLK_EDGE_SEL <= O_CLK_EDGE_SEL;
            O_dac_source   <= O_dac_source  ;
        end
    end




generate
if(CMOS_LVDS == 0)
begin : CMOS_0125A_1
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_BBP_MODE <= 4'b000;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h3C) & S_address_select0)
            O_BBP_MODE <= S_MM_write_data[3:0];
        else
            O_BBP_MODE <= O_BBP_MODE;
    end
end
else if(CMOS_LVDS == 1)
begin : CMOS_67_1
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_BBP_MODE <= 4'b110;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h3C) & S_address_select0)
            O_BBP_MODE <= S_MM_write_data[3:0];
        else
            O_BBP_MODE <= O_BBP_MODE;
    end
end
else if(CMOS_LVDS == 2)  
begin : LVDS_34_1
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_BBP_MODE <= 4'b011;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h3C) & S_address_select0)
            O_BBP_MODE <= S_MM_write_data[3:0];
        else
            O_BBP_MODE <= O_BBP_MODE;
    end
end
//else if(CMOS_LVDS == 3)
//begin : LVDS_89_1
//    always @(posedge I_sys_clk or negedge S_reset_n)
//    begin
//        if(~S_reset_n)
//            O_BBP_MODE <= 4'b1000;
//        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h3C) & S_address_select0)
//            O_BBP_MODE <= S_MM_write_data[3:0];
//        else
//            O_BBP_MODE <= O_BBP_MODE;
//    end
//end
else//if(CMOS_LVDS == 4)  
begin : CMOS_BC_1
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_BBP_MODE <= 4'b1011;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h3C) & S_address_select0)
            O_BBP_MODE <= S_MM_write_data[3:0];
        else
            O_BBP_MODE <= O_BBP_MODE;
    end
end
endgenerate

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_clk_sel <= 2'b00;
        else if((O_BBP_MODE == 4'b011) || (O_BBP_MODE == 4'b1001) || (O_BBP_MODE == 4'b1011))
            O_clk_sel <= 2'b00;
        else if((O_BBP_MODE == 4'b100) || (O_BBP_MODE == 4'b1100))
            O_clk_sel <= 2'b01;
        else if((O_BBP_MODE == 4'b0000) || (O_BBP_MODE == 4'b0001) || (O_BBP_MODE == 4'b1010))
            O_clk_sel <= 2'b00;
        else if(O_BBP_MODE == 4'b0010)
            O_clk_sel <= 2'b01;
        else if((O_BBP_MODE == 4'b0101) || (O_BBP_MODE == 4'b1000))
            O_clk_sel <= 2'b11;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            S_spi_div_tmp <= 16'd4;//250M/(4+1)/2=25M
            //S_spi_div_tmp <= 6'd2;//250M/(2+1)/2=41.6M
        end
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h68) & S_address_select0)
        begin
            S_spi_div_tmp <= S_MM_write_data[15:0] ;
        end
        else
        begin
            S_spi_div_tmp    <= S_spi_div_tmp   ;
        end
    end

reg              S_MSB_Flag     ;
    reg              S_wr_flag      ;
reg    [2 :0]    S_burst_num    ;
    reg    [11:0]    S_wr_address   ;
    reg    [7 :0]    S_wr_data1     ;
    reg    [7 :0]    S_wr_data2     ;
    reg    [7 :0]    S_wr_data3     ;
    reg    [7 :0]    S_wr_data4     ;
    reg    [7 :0]    S_wr_data5     ;
    reg    [7 :0]    S_wr_data6     ;
    reg    [7 :0]    S_wr_data7     ;
    reg    [7 :0]    S_wr_data8     ;
reg    [16:0]    S_counter      ;
reg              S_WR_START     ;
reg              S_RD_VALID     ;
    reg    [7:0]     S_cycle_counter;
reg    [23:0]    S_shift_data0  ;
reg              S_SPI_MISO     ;
    reg    [7:0]     S_shift_data1  ;
    reg    [7:0]     S_shift_data2  ;
    reg    [7:0]     S_shift_data3  ;
    reg    [7:0]     S_shift_data4  ;
    reg    [7:0]     S_shift_data5  ;
    reg    [7:0]     S_shift_data6  ;
    reg    [7:0]     S_shift_data7  ;
    reg    [7:0]     S_shift_data8  ;
    
reg   S_SPI_EN;
reg   S_SCLK_POS;
reg   S_SCLK_NEG;
    reg   S_SCLK_NEG_DFF1;
    reg   S_SCLK_NEG_DFF2;
    reg   S_SCLK_NEG_DFF3;

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            S_wr_flag   <= 1'b1;
            S_burst_num <= 3'b111;
        end
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h40) & S_address_select0)
        begin
            S_wr_flag   <= S_MM_write_data[0]  ;
            S_burst_num <= S_MM_write_data[6:4];
        end
        else
        begin
            S_wr_flag   <= S_wr_flag  ;
            S_burst_num <= S_burst_num;
        end
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_data1 <= 8'h55;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h44) & S_address_select0)
            S_wr_data1 <= S_MM_write_data[7:0];
        else
            S_wr_data1 <= S_wr_data1;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_data2 <= 8'h55;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h48) & S_address_select0)
            S_wr_data2 <= S_MM_write_data[7:0];
        else
            S_wr_data2 <= S_wr_data2;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_data3 <= 8'h55;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h4C) & S_address_select0)
            S_wr_data3 <= S_MM_write_data[7:0];
        else
            S_wr_data3 <= S_wr_data3;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_data4 <= 8'h55;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h50) & S_address_select0)
            S_wr_data4 <= S_MM_write_data[7:0];
        else
            S_wr_data4 <= S_wr_data4;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_data5 <= 8'h55;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h54) & S_address_select0)
            S_wr_data5 <= S_MM_write_data[7:0];
        else
            S_wr_data5 <= S_wr_data5;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_data6 <= 8'h55;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h58) & S_address_select0)
            S_wr_data6 <= S_MM_write_data[7:0];
        else
            S_wr_data6 <= S_wr_data6;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_data7 <= 8'h55;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h5C) & S_address_select0)
            S_wr_data7 <= S_MM_write_data[7:0];
        else
            S_wr_data7 <= S_wr_data7;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_data8 <= 8'h55;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h60) & S_address_select0)
            S_wr_data8 <= S_MM_write_data[7:0];
        else
            S_wr_data8 <= S_wr_data8;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_address <= 12'hAAA;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h64) & S_address_select0)
            S_wr_address <= S_MM_write_data[11:0];
        else
            S_wr_address <= S_wr_address;
    end


    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_WR_START <= 1'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h64) & S_address_select0)
            S_WR_START <= 1'b1 & S_SPI_EN;
        //else if(S_reset_flag)
        //    S_WR_START <= 1'b1;
        else if(S_WR_START & (S_counter == 17'd0))
            S_WR_START <= 1'b0;
        else
            S_WR_START <= S_WR_START;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            S_MSB_Flag <= 1'b1;
            O_SPI_SEL  <= 3'b0;
        end
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h70) & S_address_select0)
        begin
            S_MSB_Flag <= S_MM_write_data[0]  ;
            O_SPI_SEL  <= S_MM_write_data[3:1];
        end
        else
        begin
            S_MSB_Flag <= S_MSB_Flag;
            O_SPI_SEL  <= O_SPI_SEL ;
        end
    end

    //================SPI CONTROL============================
    //================SPI CONTROL============================
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n) begin
            S_spi_div <= 16'h3;
        end else begin
            if(S_counter == 17'd0)
                S_spi_div <= S_spi_div_tmp;
        end    
    end
       
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n) begin
            S_counter <= 17'b0;
        end else begin
            if(S_counter == {S_spi_div,1'b1})
                S_counter <= 17'b0;
            else
                S_counter <= S_counter + 1'b1;
        end    
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_cycle_counter <= 8'd30;
        else if(S_WR_START & (S_counter == 17'd0))
            S_cycle_counter <= 8'd0;
        else if(S_counter == 17'd0)
            if(S_cycle_counter == (8'd30 + {2'b0,S_burst_num,3'b000}))
                S_cycle_counter <= S_cycle_counter;
            else
                S_cycle_counter <= S_cycle_counter + 1'b1;
        else
            S_cycle_counter <= S_cycle_counter;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_shift_data0 <= 24'b0;
        else if(S_WR_START & (S_counter == 17'd0))
            if(S_MSB_Flag)
                S_shift_data0 <= {S_wr_flag,S_burst_num,S_wr_address,S_wr_data1};
            else
                S_shift_data0 <= {S_wr_data1,S_wr_flag,S_burst_num,S_wr_address};
        else if((S_SCLK_POS) & (S_cycle_counter == 8'd24))
            S_shift_data0 <= {S_wr_data2,S_wr_data3,S_wr_data4};
        else if((S_SCLK_POS) & (S_cycle_counter == 8'd48))
            S_shift_data0 <= {S_wr_data5,S_wr_data6,S_wr_data7};
        else if((S_SCLK_POS) & (S_cycle_counter == 8'd72))
            S_shift_data0 <= {S_wr_data8,S_wr_data8,S_wr_data8};
        else if((S_SCLK_POS) & (S_cycle_counter >= 8'd01) & (S_cycle_counter <= (8'd23 + {2'b0,S_burst_num,3'b000})))
            if(S_MSB_Flag)
                S_shift_data0 <= {S_shift_data0[22:0],1'b0};
            else
                S_shift_data0 <= {1'b0,S_shift_data0[23:1]};
        else
            S_shift_data0 <= S_shift_data0;
    end
    //assign  O_SPI_MOSI = S_MSB_Flag ? S_shift_data0[23] : S_shift_data0[0];
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_SPI_MOSI <= 1'b1;
        else
            O_SPI_MOSI <= S_MSB_Flag ? S_shift_data0[23] : S_shift_data0[0];
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_SPI_MISO <= 1'b1;
        else
            S_SPI_MISO <= I_SPI_MISO;
    end    
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_shift_data1 <= 8'b0;
        else if((S_SCLK_NEG_DFF3) & (S_cycle_counter >= (8'd17 + {2'b0,3'b000,3'b000})) & (S_cycle_counter <= (8'd24 + {2'b0,3'b000,3'b000})))
            if(S_MSB_Flag)
                S_shift_data1 <= {S_shift_data1[6:0],S_SPI_MISO};
            else
                S_shift_data1 <= {S_SPI_MISO,S_shift_data1[7:1]};
        else
            S_shift_data1 <= S_shift_data1;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_shift_data2 <= 8'b0;
        else if((S_SCLK_NEG_DFF3) & (S_cycle_counter >= (8'd17 + {2'b0,3'b001,3'b000})) & (S_cycle_counter <= (8'd24 + {2'b0,3'b001,3'b000})))
            if(S_MSB_Flag)
                S_shift_data2 <= {S_shift_data2[6:0],S_SPI_MISO};
            else
                S_shift_data2 <= {S_SPI_MISO,S_shift_data2[7:1]};
        else
            S_shift_data2 <= S_shift_data2;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_shift_data3 <= 8'b0;
        else if((S_SCLK_NEG_DFF3) & (S_cycle_counter >= (8'd17 + {2'b0,3'b010,3'b000})) & (S_cycle_counter <= (8'd24 + {2'b0,3'b010,3'b000})))
            if(S_MSB_Flag)
                S_shift_data3 <= {S_shift_data3[6:0],S_SPI_MISO};
            else
                S_shift_data3 <= {S_SPI_MISO,S_shift_data3[7:1]};
        else
            S_shift_data3 <= S_shift_data3;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_shift_data4 <= 8'b0;
        else if((S_SCLK_NEG_DFF3) & (S_cycle_counter >= (8'd17 + {2'b0,3'b011,3'b000})) & (S_cycle_counter <= (8'd24 + {2'b0,3'b011,3'b000})))
            if(S_MSB_Flag)
                S_shift_data4 <= {S_shift_data4[6:0],S_SPI_MISO};
            else
                S_shift_data4 <= {S_SPI_MISO,S_shift_data4[7:1]};
        else
            S_shift_data4 <= S_shift_data4;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_shift_data5 <= 8'b0;
        else if((S_SCLK_NEG_DFF3) & (S_cycle_counter >= (8'd17 + {2'b0,3'b100,3'b000})) & (S_cycle_counter <= (8'd24 + {2'b0,3'b100,3'b000})))
            if(S_MSB_Flag)
                S_shift_data5 <= {S_shift_data5[6:0],S_SPI_MISO};
            else
                S_shift_data5 <= {S_SPI_MISO,S_shift_data5[7:1]};
        else
            S_shift_data5 <= S_shift_data5;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_shift_data6 <= 8'b0;
        else if((S_SCLK_NEG_DFF3) & (S_cycle_counter >= (8'd17 + {2'b0,3'b101,3'b000})) & (S_cycle_counter <= (8'd24 + {2'b0,3'b101,3'b000})))
            if(S_MSB_Flag)
                S_shift_data6 <= {S_shift_data6[6:0],S_SPI_MISO};
            else
                S_shift_data6 <= {S_SPI_MISO,S_shift_data6[7:1]};
        else
            S_shift_data6 <= S_shift_data6;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_shift_data7 <= 8'b0;
        else if((S_SCLK_NEG_DFF3) & (S_cycle_counter >= (8'd17 + {2'b0,3'b110,3'b000})) & (S_cycle_counter <= (8'd24 + {2'b0,3'b110,3'b000})))
            if(S_MSB_Flag)
                S_shift_data7 <= {S_shift_data7[6:0],S_SPI_MISO};
            else
                S_shift_data7 <= {S_SPI_MISO,S_shift_data7[7:1]};
        else
            S_shift_data7 <= S_shift_data7;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_shift_data8 <= 8'b0;
        else if((S_SCLK_NEG_DFF3) & (S_cycle_counter >= (8'd17 + {2'b0,3'b111,3'b000})) & (S_cycle_counter <= (8'd24 + {2'b0,3'b111,3'b000})))
            if(S_MSB_Flag)
                S_shift_data8 <= {S_shift_data8[6:0],S_SPI_MISO};
            else
                S_shift_data8 <= {S_SPI_MISO,S_shift_data8[7:1]};
        else
            S_shift_data8 <= S_shift_data8;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n) begin
            S_RD_VALID <= 1'b0;
        //end else if(S_WR_START & (S_counter == 17'd0)) begin
        end else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h40) & S_address_select0) begin
            S_RD_VALID <= 1'b0;
        end else if((S_SCLK_NEG_DFF3) & (S_cycle_counter == 8'd24)) begin
            S_RD_VALID <= 1'b1;
        end else begin
            S_RD_VALID <= S_RD_VALID;
        end
    end    
     
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_SPI_EN <= 1'b1;
        else if(S_WR_START & (S_counter == 17'd0))
            S_SPI_EN <= 1'b0;
        else if((S_counter == 17'd0) & (S_cycle_counter == (8'd23 + {2'b0,S_burst_num,3'b000})))
            S_SPI_EN <= 1'b1;
        else
            S_SPI_EN <= S_SPI_EN;
    end
    
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_SPI_EN <= 1'b1;
        else
            O_SPI_EN <= S_SPI_EN;
    end
reg   S_SPI_CLK;
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_SPI_CLK <= 1'b0;
        //else if((S_counter == {1'b0,S_spi_div}) || (S_counter == {S_spi_div,1'b1}))
        //    S_SPI_CLK <= ~ S_SPI_CLK;
        else if(S_counter == {1'b0,S_spi_div})
            S_SPI_CLK <= 1'b1;
        else if(S_counter == {S_spi_div,1'b1})
            S_SPI_CLK <= 1'b0;
        else
            S_SPI_CLK <= S_SPI_CLK;
    end
    //assign  O_SPI_CLK = S_SPI_CLK & ~O_SPI_EN;
     
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_SPI_CLK <= 1'b0;
        else
            O_SPI_CLK <= S_SPI_CLK & ~S_SPI_EN;
    end
    
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n) begin
            S_SCLK_POS <= 1'b0;
        end else if(S_counter == ({1'b0,S_spi_div} - 'b1)) begin
            S_SCLK_POS <= 1'b1;
        end else begin
            S_SCLK_POS <= 1'b0;
        end
    end
    
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n) begin
            S_SCLK_NEG <= 1'b0;
        end else if(S_counter == {S_spi_div,1'b0}) begin
            S_SCLK_NEG <= 1'b1;
        end else begin
            S_SCLK_NEG <= 1'b0;
        end
    end
    
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n) begin
            S_SCLK_NEG_DFF1 <= 1'b0;
            S_SCLK_NEG_DFF2 <= 1'b0;
            S_SCLK_NEG_DFF3 <= 1'b0;
        end else begin
            S_SCLK_NEG_DFF1 <= S_SCLK_NEG;
            S_SCLK_NEG_DFF2 <= S_SCLK_NEG_DFF1;
            S_SCLK_NEG_DFF3 <= S_SCLK_NEG_DFF2;
        end
    end
    
    //================SPI CONTROL============================
    //================SPI CONTROL============================





    reg     S_trig_restart_Mode;
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_trig_restart <= 2'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hA0) & S_address_select0)
            O_trig_restart <= S_MM_write_data[1:0];
        else if(S_trig_restart_Mode)
            O_trig_restart <= 2'b0;
        else
            O_trig_restart <= O_trig_restart;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_trig_restart_Mode <= 1'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hA0) & S_address_select0)
            S_trig_restart_Mode <= S_MM_write_data[2];
        else
            S_trig_restart_Mode <= S_trig_restart_Mode;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_reg_fft_cnt <= 14'd8192;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hA4) & S_address_select0)
            O_reg_fft_cnt <= S_MM_write_data[13:0];
        else
            O_reg_fft_cnt <= O_reg_fft_cnt;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            O_adc_chan_sel <= 2'b11;
            O_dac_chan_sel <= 2'b11;
        end
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hA8) & S_address_select0)
        begin
            O_adc_chan_sel <= S_MM_write_data[1:0];
            O_dac_chan_sel <= S_MM_write_data[5:4];
        end
        else
        begin
            O_adc_chan_sel <= O_adc_chan_sel;
            O_dac_chan_sel <= O_dac_chan_sel;
        end
    end

    reg   [2:0]    S_wr_once_finish_dly;
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_once_finish_dly <= 3'h0;
        else
            S_wr_once_finish_dly <= {S_wr_once_finish_dly[1:0],I_burst_state[8]};
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_adc_fifo_reset <= 1'd0;
        else if(~S_wr_once_finish_dly[2] & S_wr_once_finish_dly[1])
            O_adc_fifo_reset <= 1'd0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hAC) & S_address_select0)
            O_adc_fifo_reset <= S_MM_write_data[0];
        else
            O_adc_fifo_reset <= O_adc_fifo_reset;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TDD_Control <= 2'd0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hB0) & S_address_select0)
            O_TDD_Control <= S_MM_write_data[1:0];
        else
            O_TDD_Control <= O_TDD_Control;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_period_counter <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hB4) & S_address_select0)
            O_period_counter <= S_MM_write_data;
        else
            O_period_counter <= O_period_counter;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_R_counter1 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h00) & S_address_select3)
            O_TXNRX_R_counter1 <= S_MM_write_data;
        else
            O_TXNRX_R_counter1 <= O_TXNRX_R_counter1;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_R_counter2 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h04) & S_address_select3)
            O_TXNRX_R_counter2 <= S_MM_write_data;
        else
            O_TXNRX_R_counter2 <= O_TXNRX_R_counter2;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_R_counter3 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h08) & S_address_select3)
            O_TXNRX_R_counter3 <= S_MM_write_data;
        else
            O_TXNRX_R_counter3 <= O_TXNRX_R_counter3;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_R_counter4 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h0c) & S_address_select3)
            O_TXNRX_R_counter4 <= S_MM_write_data;
        else
            O_TXNRX_R_counter4 <= O_TXNRX_R_counter4;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_R_counter5 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h10) & S_address_select3)
            O_TXNRX_R_counter5 <= S_MM_write_data;
        else
            O_TXNRX_R_counter5 <= O_TXNRX_R_counter5;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_R_counter6 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h14) & S_address_select3)
            O_TXNRX_R_counter6 <= S_MM_write_data;
        else
            O_TXNRX_R_counter6 <= O_TXNRX_R_counter6;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_R_counter7 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h18) & S_address_select3)
            O_TXNRX_R_counter7 <= S_MM_write_data;
        else
            O_TXNRX_R_counter7 <= O_TXNRX_R_counter7;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_R_counter8 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h1c) & S_address_select3)
            O_TXNRX_R_counter8 <= S_MM_write_data;
        else
            O_TXNRX_R_counter8 <= O_TXNRX_R_counter8;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_F_counter1 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h20) & S_address_select3)
            O_TXNRX_F_counter1 <= S_MM_write_data;
        else
            O_TXNRX_F_counter1 <= O_TXNRX_F_counter1;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_F_counter2 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h24) & S_address_select3)
            O_TXNRX_F_counter2 <= S_MM_write_data;
        else
            O_TXNRX_F_counter2 <= O_TXNRX_F_counter2;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_F_counter3 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h28) & S_address_select3)
            O_TXNRX_F_counter3 <= S_MM_write_data;
        else
            O_TXNRX_F_counter3 <= O_TXNRX_F_counter3;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_F_counter4 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h2c) & S_address_select3)
            O_TXNRX_F_counter4 <= S_MM_write_data;
        else
            O_TXNRX_F_counter4 <= O_TXNRX_F_counter4;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_F_counter5 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h30) & S_address_select3)
            O_TXNRX_F_counter5 <= S_MM_write_data;
        else
            O_TXNRX_F_counter5 <= O_TXNRX_F_counter5;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_F_counter6 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h34) & S_address_select3)
            O_TXNRX_F_counter6 <= S_MM_write_data;
        else
            O_TXNRX_F_counter6 <= O_TXNRX_F_counter6;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_F_counter7 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h38) & S_address_select3)
            O_TXNRX_F_counter7 <= S_MM_write_data;
        else
            O_TXNRX_F_counter7 <= O_TXNRX_F_counter7;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_TXNRX_F_counter8 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h3c) & S_address_select3)
            O_TXNRX_F_counter8 <= S_MM_write_data;
        else
            O_TXNRX_F_counter8 <= O_TXNRX_F_counter8;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_R_counter1 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h40) & S_address_select3)
            O_ENABLE_R_counter1 <= S_MM_write_data;
        else
            O_ENABLE_R_counter1 <= O_ENABLE_R_counter1;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_R_counter2 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h44) & S_address_select3)
            O_ENABLE_R_counter2 <= S_MM_write_data;
        else
            O_ENABLE_R_counter2 <= O_ENABLE_R_counter2;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_R_counter3 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h48) & S_address_select3)
            O_ENABLE_R_counter3 <= S_MM_write_data;
        else
            O_ENABLE_R_counter3 <= O_ENABLE_R_counter3;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_R_counter4 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h4c) & S_address_select3)
            O_ENABLE_R_counter4 <= S_MM_write_data;
        else
            O_ENABLE_R_counter4 <= O_ENABLE_R_counter4;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_R_counter5 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h50) & S_address_select3)
            O_ENABLE_R_counter5 <= S_MM_write_data;
        else
            O_ENABLE_R_counter5 <= O_ENABLE_R_counter5;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_R_counter6 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h54) & S_address_select3)
            O_ENABLE_R_counter6 <= S_MM_write_data;
        else
            O_ENABLE_R_counter6 <= O_ENABLE_R_counter6;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_R_counter7 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h58) & S_address_select3)
            O_ENABLE_R_counter7 <= S_MM_write_data;
        else
            O_ENABLE_R_counter7 <= O_ENABLE_R_counter7;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_R_counter8 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h5c) & S_address_select3)
            O_ENABLE_R_counter8 <= S_MM_write_data;
        else
            O_ENABLE_R_counter8 <= O_ENABLE_R_counter8;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_F_counter1 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h60) & S_address_select3)
            O_ENABLE_F_counter1 <= S_MM_write_data;
        else
            O_ENABLE_F_counter1 <= O_ENABLE_F_counter1;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_F_counter2 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h64) & S_address_select3)
            O_ENABLE_F_counter2 <= S_MM_write_data;
        else
            O_ENABLE_F_counter2 <= O_ENABLE_F_counter2;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_F_counter3 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h68) & S_address_select3)
            O_ENABLE_F_counter3 <= S_MM_write_data;
        else
            O_ENABLE_F_counter3 <= O_ENABLE_F_counter3;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_F_counter4 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h6c) & S_address_select3)
            O_ENABLE_F_counter4 <= S_MM_write_data;
        else
            O_ENABLE_F_counter4 <= O_ENABLE_F_counter4;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_F_counter5 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h70) & S_address_select3)
            O_ENABLE_F_counter5 <= S_MM_write_data;
        else
            O_ENABLE_F_counter5 <= O_ENABLE_F_counter5;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_F_counter6 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h74) & S_address_select3)
            O_ENABLE_F_counter6 <= S_MM_write_data;
        else
            O_ENABLE_F_counter6 <= O_ENABLE_F_counter6;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_F_counter7 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h78) & S_address_select3)
            O_ENABLE_F_counter7 <= S_MM_write_data;
        else
            O_ENABLE_F_counter7 <= O_ENABLE_F_counter7;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ENABLE_F_counter8 <= 32'hffffffff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h7c) & S_address_select3)
            O_ENABLE_F_counter8 <= S_MM_write_data;
        else
            O_ENABLE_F_counter8 <= O_ENABLE_F_counter8;
    end
/*
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch0_cfg_qec_est_ena <= 1'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h80) & S_address_select3)
            O_ch0_cfg_qec_est_ena <= S_MM_write_data[0];
        else
            O_ch0_cfg_qec_est_ena <= O_ch0_cfg_qec_est_ena;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch0_cfg_qec_est_tdd_delay <= 8'h0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h84) & S_address_select3)
            O_ch0_cfg_qec_est_tdd_delay <= S_MM_write_data[7:0];
        else
            O_ch0_cfg_qec_est_tdd_delay <= O_ch0_cfg_qec_est_tdd_delay;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch0_cfg_qec_est_accu_num <= 4'h0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h88) & S_address_select3)
            O_ch0_cfg_qec_est_accu_num <= S_MM_write_data[3:0];
        else
            O_ch0_cfg_qec_est_accu_num <= O_ch0_cfg_qec_est_accu_num;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch0_cfg_qec_est_dc_mode <= 1'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h8C) & S_address_select3)
            O_ch0_cfg_qec_est_dc_mode <= S_MM_write_data[0];
        else
            O_ch0_cfg_qec_est_dc_mode <= O_ch0_cfg_qec_est_dc_mode;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch0_cfg_qec_est_dc_len <= 2'h0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h90) & S_address_select3)
            O_ch0_cfg_qec_est_dc_len <= S_MM_write_data[1:0];
        else
            O_ch0_cfg_qec_est_dc_len <= O_ch0_cfg_qec_est_dc_len;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch0_cfg_qec_est_gain_delay_mode <= 1'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h94) & S_address_select3)
            O_ch0_cfg_qec_est_gain_delay_mode <= S_MM_write_data[0];
        else
            O_ch0_cfg_qec_est_gain_delay_mode <= O_ch0_cfg_qec_est_gain_delay_mode;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch0_cfg_qec_est_gain_delay_len <= 7'h0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h98) & S_address_select3)
            O_ch0_cfg_qec_est_gain_delay_len <= S_MM_write_data[6:0];
        else
            O_ch0_cfg_qec_est_gain_delay_len <= O_ch0_cfg_qec_est_gain_delay_len;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch0_cfg_qec_info_select <= 2'h0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h9C) & S_address_select3)
            O_ch0_cfg_qec_info_select <= S_MM_write_data[1:0];
        else
            O_ch0_cfg_qec_info_select <= O_ch0_cfg_qec_info_select;
    end
 
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch1_cfg_qec_est_ena <= 1'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hC0) & S_address_select3)
            O_ch1_cfg_qec_est_ena <= S_MM_write_data[0];
        else
            O_ch1_cfg_qec_est_ena <= O_ch1_cfg_qec_est_ena;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch1_cfg_qec_est_tdd_delay <= 8'h0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hC4) & S_address_select3)
            O_ch1_cfg_qec_est_tdd_delay <= S_MM_write_data[7:0];
        else
            O_ch1_cfg_qec_est_tdd_delay <= O_ch1_cfg_qec_est_tdd_delay;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch1_cfg_qec_est_accu_num <= 4'h0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hC8) & S_address_select3)
            O_ch1_cfg_qec_est_accu_num <= S_MM_write_data[3:0];
        else
            O_ch1_cfg_qec_est_accu_num <= O_ch1_cfg_qec_est_accu_num;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch1_cfg_qec_est_dc_mode <= 1'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hCC) & S_address_select3)
            O_ch1_cfg_qec_est_dc_mode <= S_MM_write_data[0];
        else
            O_ch1_cfg_qec_est_dc_mode <= O_ch1_cfg_qec_est_dc_mode;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch1_cfg_qec_est_dc_len <= 2'h0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hD0) & S_address_select3)
            O_ch1_cfg_qec_est_dc_len <= S_MM_write_data[1:0];
        else
            O_ch1_cfg_qec_est_dc_len <= O_ch1_cfg_qec_est_dc_len;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch1_cfg_qec_est_gain_delay_mode <= 1'b0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hD4) & S_address_select3)
            O_ch1_cfg_qec_est_gain_delay_mode <= S_MM_write_data[0];
        else
            O_ch1_cfg_qec_est_gain_delay_mode <= O_ch1_cfg_qec_est_gain_delay_mode;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch1_cfg_qec_est_gain_delay_len <= 7'h0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hD8) & S_address_select3)
            O_ch1_cfg_qec_est_gain_delay_len <= S_MM_write_data[6:0];
        else
            O_ch1_cfg_qec_est_gain_delay_len <= O_ch1_cfg_qec_est_gain_delay_len;
    end
      
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_ch1_cfg_qec_info_select <= 2'h0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hDC) & S_address_select3)
            O_ch1_cfg_qec_info_select <= S_MM_write_data[1:0];
        else
            O_ch1_cfg_qec_info_select <= O_ch1_cfg_qec_info_select;
    end



reg    [10:0]     S_fifo64_data_rx_count_max;
reg    [10:0]     S_fifo64_data_rx_count_min;
reg    [10:0]     S_fifo64_data_tx_count_max;
reg    [10:0]     S_fifo64_data_tx_count_min;
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_fifo64_data_rx_count_max <= 11'd0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hD0) & S_address_select0)
            S_fifo64_data_rx_count_max <= 11'd0;
        else if(S_fifo64_data_rx_count_max <= I_fifo64_data_rx_count)
            S_fifo64_data_rx_count_max <= I_fifo64_data_rx_count;
        else
            S_fifo64_data_rx_count_max <= S_fifo64_data_rx_count_max;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_fifo64_data_rx_count_min <= 11'h7ff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hD0) & S_address_select0)
            S_fifo64_data_rx_count_min <= 11'h7ff;
        else if(S_fifo64_data_rx_count_min >= I_fifo64_data_rx_count)
            S_fifo64_data_rx_count_min <= I_fifo64_data_rx_count;
        else
            S_fifo64_data_rx_count_min <= S_fifo64_data_rx_count_min;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_fifo64_data_tx_count_max <= 11'd0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hDC) & S_address_select0)
            S_fifo64_data_tx_count_max <= 11'd0;
        else if(S_fifo64_data_tx_count_max <= I_fifo64_data_tx_count)
            S_fifo64_data_tx_count_max <= I_fifo64_data_tx_count;
        else
            S_fifo64_data_tx_count_max <= S_fifo64_data_tx_count_max;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_fifo64_data_tx_count_min <= 11'h7ff;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hDC) & S_address_select0)
            S_fifo64_data_tx_count_min <= 11'h7ff;
        else if(S_fifo64_data_tx_count_min >= I_fifo64_data_tx_count)
            S_fifo64_data_tx_count_min <= I_fifo64_data_tx_count;
        else
            S_fifo64_data_tx_count_min <= S_fifo64_data_tx_count_min;
    end
*/
    reg    [15:0]    S_burst_counter;
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_burst_counter <= 16'h0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hD8) & S_address_select0)
            S_burst_counter <= 16'h0;
        else if(I_burst_state[7:0] == 8'h80)
            S_burst_counter <= S_burst_counter + 1'b1;
        else
            S_burst_counter <= S_burst_counter;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_prbs_seq_Q_key <= 16'h546c;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hEC) & S_address_select0)
            O_prbs_seq_Q_key <= S_MM_write_data[15:0];
        else
            O_prbs_seq_Q_key <= O_prbs_seq_Q_key;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_HP0_Address_Base <= 32'd0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hF0) & S_address_select0)
            O_HP0_Address_Base <= S_MM_write_data[31:0];
        else
            O_HP0_Address_Base <= O_HP0_Address_Base;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_HP0_Address_Base1 <= 32'd0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hF4) & S_address_select0)
            O_HP0_Address_Base1 <= S_MM_write_data[31:0];
        else
            O_HP0_Address_Base1 <= O_HP0_Address_Base1;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_HP0_BURST_LEN <= 8'd15;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hF8) & S_address_select0)
            O_HP0_BURST_LEN <= S_MM_write_data[7:0];
        else
            O_HP0_BURST_LEN <= O_HP0_BURST_LEN;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_HP0_WR_LEN <= 32'd4096;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h1C) & S_address_select0)
            O_HP0_WR_LEN <= S_MM_write_data[31:0];
        else
            O_HP0_WR_LEN <= O_HP0_WR_LEN;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_HP0_WR_LEN1 <= 32'd4096;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hFC) & S_address_select0)
            O_HP0_WR_LEN1 <= S_MM_write_data[31:0];
        else
            O_HP0_WR_LEN1 <= O_HP0_WR_LEN1;
    end
     
    reg     [31:0]  S_fifo64_overflow;
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_fifo64_overflow <= 32'b0;
        else if(I_fifo64_overflow)
            S_fifo64_overflow <= S_fifo64_overflow + 1'b1;
        else
            S_fifo64_overflow <= S_fifo64_overflow;
    end
      
    reg    [31:0]   S_Avalon_S0_readdata;
    reg    [ 4:0]   S_CNTVALUEOUT1;
    
    always @(posedge I_sys_clk)
    begin
        S_CNTVALUEOUT1 <= I_CNTVALUEOUT1 ;
    end
    
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_MM_read_data0 <= 32'h0;
        else if(S_MM_rd_pulse)
            case(S_MM_address[7:0])
                8'h00:   S_MM_read_data0 <= 32'h20241211;
                8'h04:   S_MM_read_data0 <= S_REG_TEST0;
                8'h08:   S_MM_read_data0 <= {29'b0,O_RESETB_QEC,O_RESETB_FPGA,O_RESETB_AD};
                8'h0C:   S_MM_read_data0 <= {14'b0,O_PLL_CTRL,I_CTRL_OUT,O_AD_PIN_CTRL};

                8'h10:   S_MM_read_data0 <= {28'b0,O_burst_rx_control,O_prbs_start};             
                8'h14:   S_MM_read_data0 <= {29'b0,I_prbs_error3,I_prbs_error2,I_prbs_error1};
                8'h18:   S_MM_read_data0 <= I_prbs_error_counter1;
                8'h1C:   S_MM_read_data0 <= O_HP0_WR_LEN;//I_prbs_error_counter2;
                8'h20:   S_MM_read_data0 <= I_prbs_error_counter3;
                8'h24:   S_MM_read_data0 <= S_lvds_cap_ctrl;
                8'h28:   S_MM_read_data0 <= I_lvds_cap_status;
                8'h2C:   S_MM_read_data0 <= {16'b0,3'b0,S_CNTVALUEOUT1,3'b0,O_CNTVALUEIN1};

                8'h30:   S_MM_read_data0 <= {28'b0,O_adc_control};
                8'h34:   S_MM_read_data0 <= {21'b0,O_TX_FRAME_EN,O_txfir_sel,O_FB_CLK_EN,O_rxdata2txbuff_en,O_tx_fir_bypsss,O_rx_fir_bypsss,O_dac_control};
                8'h38:   S_MM_read_data0 <= {29'b0,O_dac_source,O_CLK_EDGE_SEL};
                8'h3C:   S_MM_read_data0 <= {28'b0,O_BBP_MODE};

                8'h40:   S_MM_read_data0 <= {25'b0,S_burst_num,3'b0,S_wr_flag};
                8'h44:   S_MM_read_data0 <= {24'b0,S_wr_data1  };
                8'h48:   S_MM_read_data0 <= {24'b0,S_wr_data2  };
                8'h4C:   S_MM_read_data0 <= {24'b0,S_wr_data3  };
                8'h50:   S_MM_read_data0 <= {24'b0,S_wr_data4  };
                8'h54:   S_MM_read_data0 <= {24'b0,S_wr_data5  };
                8'h58:   S_MM_read_data0 <= {24'b0,S_wr_data6  };
                8'h5C:   S_MM_read_data0 <= {24'b0,S_wr_data7  };
                8'h60:   S_MM_read_data0 <= {24'b0,S_wr_data8  };
                8'h64:   S_MM_read_data0 <= {20'b0,S_wr_address};
                8'h68:   S_MM_read_data0 <= {16'b0,S_spi_div};
                8'h6c:   S_MM_read_data0 <= {31'b0,S_RD_VALID};

                8'h70:   S_MM_read_data0 <= {28'b0,O_SPI_SEL,S_MSB_Flag};
                8'h74:   S_MM_read_data0 <= {24'b0,S_shift_data1};
                8'h78:   S_MM_read_data0 <= {24'b0,S_shift_data2};
                8'h7C:   S_MM_read_data0 <= {24'b0,S_shift_data3};
                8'h80:   S_MM_read_data0 <= {24'b0,S_shift_data4};
                8'h84:   S_MM_read_data0 <= {24'b0,S_shift_data5};
                8'h88:   S_MM_read_data0 <= {24'b0,S_shift_data6};
                8'h8C:   S_MM_read_data0 <= {24'b0,S_shift_data7};
                8'h90:   S_MM_read_data0 <= {24'b0,S_shift_data8};

                //8'h94:   S_MM_read_data0 <= O_AXI_S0_address     ;  
                //8'h98:   S_MM_read_data0 <= O_AXI_S0_writedata   ;    
                //8'h9C:   S_MM_read_data0 <= S_Avalon_S0_readdata ;      

                8'hA0:   S_MM_read_data0 <= {29'b0,S_trig_restart_Mode,O_trig_restart};
                8'hA4:   S_MM_read_data0 <= {18'b0,O_reg_fft_cnt};
                8'hA8:   S_MM_read_data0 <= {26'b0,O_dac_chan_sel,2'b0,O_adc_chan_sel};
                8'hAC:   S_MM_read_data0 <= {31'b0,O_adc_fifo_reset};

                8'hB0:   S_MM_read_data0 <= {30'b0,O_TDD_Control};
                8'hB4:   S_MM_read_data0 <= O_period_counter;
                //8'hB8:   S_MM_read_data0 <= O_TXNRX_R_counter1;
                //8'hBC:   S_MM_read_data0 <= O_TXNRX_F_counter1;
                
                8'hB8:   S_MM_read_data0 <= {11'd0,I_ch1_matched_counter,2'd0,I_ch1_check_status};
                8'hBC:   S_MM_read_data0 <= {20'd0,O_lvds_cap_rd_addr};
                
                8'hC0:   S_MM_read_data0 <= {24'd0,1'b0,O_chip0_RX2_DATA_SEL,1'b0,O_chip0_RX1_DATA_SEL};
                //8'hC4:   S_MM_read_data0 <= {24'd0,1'b0,O_chip1_RX2_DATA_SEL,1'b0,O_chip1_RX1_DATA_SEL};
                8'hC8:   S_MM_read_data0 <= I_A_ch0_ch1_phase_diff;
                8'hCC:   S_MM_read_data0 <= I_lvds_cap_data;


                //8'hD0:   S_MM_read_data0 <= {S_fifo64_data_rx_count_max[10:3],S_fifo64_data_rx_count_min[10:3],5'b0,I_fifo64_data_rx_count[10:0]};
                8'hD4:   S_MM_read_data0 <= {16'b0,3'b0,I_CNTVALUEOUT2,3'b0,O_CNTVALUEIN2};
                8'hD8:   S_MM_read_data0 <= {S_burst_counter,7'b0,I_burst_state};
                //8'hDC:   S_MM_read_data0 <= {S_fifo64_data_tx_count_max[10:3],S_fifo64_data_tx_count_min[10:3],5'b0,I_fifo64_data_tx_count[10:0]};
                               
                8'hE0:   S_MM_read_data0 <= {S_fifo64_overflow};
                8'hE4:   S_MM_read_data0 <= {I_dataclk_1ms_cnt};
                8'hE8:   S_MM_read_data0 <= {11'd0,I_ch0_matched_counter,2'd0,I_ch0_check_status};
                8'hEC:   S_MM_read_data0 <= {16'd0,O_prbs_seq_Q_key};

                8'hF0:   S_MM_read_data0 <= O_HP0_Address_Base;
                8'hF4:   S_MM_read_data0 <= O_HP0_Address_Base1;
                8'hF8:   S_MM_read_data0 <= {24'b0,O_HP0_BURST_LEN};
                8'hFC:   S_MM_read_data0 <= O_HP0_WR_LEN1;
                default: S_MM_read_data0 <= 32'h0;
            endcase
        else
             S_MM_read_data0 <=S_MM_read_data0;
    end

    //always @(posedge I_sys_clk or negedge S_reset_n)
    //begin
    //    if(~S_reset_n) begin
    //        O_start_p                     <= 1'd0;
    //    end else begin
    //        if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h90) & S_address_select1) 
    //            O_start_p                      <= S_MM_write_data[0];
    //        else     
    //            O_start_p                     <= 1'd0;
    //    end
    //end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n) begin
            //O_ch0_cfg_dc_tracking_ena     <= 1'd0;
            //O_ch0_cfg_acc_num             <= 2'd2;
            //O_ch0_cfg_fast_settle_num     <= 8'd30;
            //O_ch0_cfg_fast_settle_coeff   <= 4'd2;
            //O_ch0_cfg_slow_settle_coeff   <= 4'd7;
            //O_ch0_cfg_read_dc_result      <= 1'd0;
            //O_ch0_cfg_slow_settle_num     <= 8'd10;
            //O_ch0_dc_fast_slow_restart_en <= 1'd1;
            //O_ch0_dc_i_th                 <= 16'd3;
            //O_ch0_dc_q_th                 <= 16'd3;
            //O_ch0_vio_cnt_th              <= 8'd10;
            //O_wait_to_alert <= 1'b0;
            //
            //O_ch1_cfg_dc_tracking_ena     <= 1'd0;
            //O_ch1_cfg_acc_num             <= 2'd2;
            //O_ch1_cfg_fast_settle_num     <= 8'd30;
            //O_ch1_cfg_fast_settle_coeff   <= 4'd2;
            //O_ch1_cfg_slow_settle_coeff   <= 4'd7;
            //O_ch1_cfg_read_dc_result      <= 1'd0;
            //O_ch1_cfg_slow_settle_num     <= 8'd10;
            //O_ch1_dc_fast_slow_restart_en <= 1'd1;
            //O_ch1_dc_i_th                 <= 16'd3;
            //O_ch1_dc_q_th                 <= 16'd3;
            //O_ch1_vio_cnt_th              <= 8'd10;
            //
            //O_phase_det_len               <= 16'd0;
            //O_cos_k               <= 12'd0;
            //O_sin_k               <= 12'd0;
            swap_port_sel         <= 1'b0;
        end else begin
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h00) & S_address_select1) O_ch0_cfg_dc_tracking_ena      <= S_MM_write_data[0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h04) & S_address_select1) O_ch0_cfg_acc_num              <= S_MM_write_data[1:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h08) & S_address_select1) O_ch0_cfg_fast_settle_num      <= S_MM_write_data[7:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h0c) & S_address_select1) O_ch0_cfg_fast_settle_coeff    <= S_MM_write_data[3:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h10) & S_address_select1) O_ch0_cfg_slow_settle_coeff    <= S_MM_write_data[3:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h14) & S_address_select1) O_ch0_cfg_read_dc_result       <= S_MM_write_data[0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h24) & S_address_select1) O_ch0_cfg_slow_settle_num      <= S_MM_write_data[7:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h28) & S_address_select1) O_ch0_dc_fast_slow_restart_en  <= S_MM_write_data[0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h2c) & S_address_select1) O_ch0_dc_i_th                  <= S_MM_write_data[15:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h30) & S_address_select1) O_ch0_dc_q_th                  <= S_MM_write_data[15:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h34) & S_address_select1) O_ch0_vio_cnt_th               <= S_MM_write_data[7:0];            
            //
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h40) & S_address_select1) O_ch1_cfg_dc_tracking_ena      <= S_MM_write_data[0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h44) & S_address_select1) O_ch1_cfg_acc_num              <= S_MM_write_data[1:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h48) & S_address_select1) O_ch1_cfg_fast_settle_num      <= S_MM_write_data[7:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h4c) & S_address_select1) O_ch1_cfg_fast_settle_coeff    <= S_MM_write_data[3:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h50) & S_address_select1) O_ch1_cfg_slow_settle_coeff    <= S_MM_write_data[3:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h54) & S_address_select1) O_ch1_cfg_read_dc_result       <= S_MM_write_data[0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h64) & S_address_select1) O_ch1_cfg_slow_settle_num      <= S_MM_write_data[7:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h68) & S_address_select1) O_ch1_dc_fast_slow_restart_en  <= S_MM_write_data[0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h6c) & S_address_select1) O_ch1_dc_i_th                  <= S_MM_write_data[15:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h70) & S_address_select1) O_ch1_dc_q_th                  <= S_MM_write_data[15:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h74) & S_address_select1) O_ch1_vio_cnt_th               <= S_MM_write_data[7:0];
            //
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h80) & S_address_select1) O_wait_to_alert               <= S_MM_write_data[0];
            //            
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h94) & S_address_select1) O_phase_det_len                <= S_MM_write_data[15:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h98) & S_address_select1) O_cos_k                        <= S_MM_write_data[11:0];
            //if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h9C) & S_address_select1) O_sin_k                        <= S_MM_write_data[11:0];
            if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'hC0) & S_address_select1) swap_port_sel                  <= S_MM_write_data[0];
        end    
    end

    reg    [23:0]     S_ch0_res_i;
    reg    [23:0]     S_ch0_res_q;
    reg    [23:0]     S_ch1_res_i;
    reg    [23:0]     S_ch1_res_q;
    
    //always @(posedge I_sys_clk)
    //begin
    //    if(I_phase_det_finish) begin
    //        S_ch0_res_i <= I_ch0_res_i;
    //        S_ch0_res_q <= I_ch0_res_q;
    //        S_ch1_res_i <= I_ch1_res_i;
    //        S_ch1_res_q <= I_ch1_res_q;
    //    end
    //end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_MM_read_data1 <= 32'h0;
        else if(S_MM_rd_pulse)
            case(S_MM_address[7:0])
                //8'h00:   S_MM_read_data1 <= {31'd0,O_ch0_cfg_dc_tracking_ena     };
                //8'h04:   S_MM_read_data1 <= {30'd0,O_ch0_cfg_acc_num             };
                //8'h08:   S_MM_read_data1 <= {24'd0,O_ch0_cfg_fast_settle_num     };
                //8'h0c:   S_MM_read_data1 <= {28'd0,O_ch0_cfg_fast_settle_coeff   };
                //8'h10:   S_MM_read_data1 <= {28'd0,O_ch0_cfg_slow_settle_coeff   };
                //8'h14:   S_MM_read_data1 <= {31'd0,O_ch0_cfg_read_dc_result      };
                //8'h18:   S_MM_read_data1 <= {18'd0,I_ch0_rpt_dc_result_i         };
                //8'h1c:   S_MM_read_data1 <= {18'd0,I_ch0_rpt_dc_result_q         };
                //8'h20:   S_MM_read_data1 <= {31'd0,I_ch0_rpt_dc_tracking_state   };
                //8'h24:   S_MM_read_data1 <= {24'd0,O_ch0_cfg_slow_settle_num     };
                //8'h28:   S_MM_read_data1 <= {24'd0,O_ch0_dc_fast_slow_restart_en };
                //8'h2c:   S_MM_read_data1 <= {16'd0,O_ch0_dc_i_th                 };
                //8'h30:   S_MM_read_data1 <= {16'd0,O_ch0_dc_q_th                 };
                //8'h34:   S_MM_read_data1 <= {24'd0,O_ch0_vio_cnt_th              };
                //8'h38:   S_MM_read_data1 <= {24'd0,I_ch0_vio_cnt_rpt             };                
                //
                //8'h40:   S_MM_read_data1 <= {31'd0,O_ch1_cfg_dc_tracking_ena     };
                //8'h44:   S_MM_read_data1 <= {30'd0,O_ch1_cfg_acc_num             };
                //8'h48:   S_MM_read_data1 <= {24'd0,O_ch1_cfg_fast_settle_num     };
                //8'h4c:   S_MM_read_data1 <= {28'd0,O_ch1_cfg_fast_settle_coeff   };
                //8'h50:   S_MM_read_data1 <= {28'd0,O_ch1_cfg_slow_settle_coeff   };
                //8'h54:   S_MM_read_data1 <= {31'd0,O_ch1_cfg_read_dc_result      };
                //8'h58:   S_MM_read_data1 <= {18'd0,I_ch1_rpt_dc_result_i         };
                //8'h5c:   S_MM_read_data1 <= {18'd0,I_ch1_rpt_dc_result_q         };
                //8'h60:   S_MM_read_data1 <= {31'd0,I_ch1_rpt_dc_tracking_state   };
                //8'h64:   S_MM_read_data1 <= {16'd0,O_ch1_cfg_slow_settle_num     };
                //8'h68:   S_MM_read_data1 <= {16'd0,O_ch1_dc_fast_slow_restart_en };
                //8'h6c:   S_MM_read_data1 <= {16'd0,O_ch1_dc_i_th                 };
                //8'h70:   S_MM_read_data1 <= {16'd0,O_ch1_dc_q_th                 };
                //8'h74:   S_MM_read_data1 <= {24'd0,O_ch1_vio_cnt_th              };
                //8'h78:   S_MM_read_data1 <= {24'd0,I_ch1_vio_cnt_rpt             };
                //
                //8'h80:   S_MM_read_data1 <= {31'd0,O_wait_to_alert             };
                //
                //8'h90:   S_MM_read_data1 <= {31'd0,O_start_p                    };
                //8'h94:   S_MM_read_data1 <= {16'd0,O_phase_det_len              };
                //8'h98:   S_MM_read_data1 <= {20'd0,O_cos_k              };
                //8'h9C:   S_MM_read_data1 <= {20'd0,O_sin_k              };
                //8'hA0:   S_MM_read_data1 <= {8'd0,S_ch0_res_i              };
                //8'hA4:   S_MM_read_data1 <= {8'd0,S_ch0_res_q              };
                //8'hA8:   S_MM_read_data1 <= {8'd0,S_ch1_res_i              };
                //8'hAc:   S_MM_read_data1 <= {8'd0,S_ch1_res_q              };
                //8'hB0:   S_MM_read_data1 <= {16'd0,I_phase_det_finish              };
                8'hC0:   S_MM_read_data1 <= {31'd0,swap_port_sel              };
                default: S_MM_read_data1 <= 32'h0;
            endcase
        else
             S_MM_read_data1 <=S_MM_read_data1;
    end
/************************************S_MM_read_data2********************************/
reg wait_to_rx;
reg [31:0] wait_to_rx_delay;
always @(posedge I_sys_clk or negedge S_reset_n)
begin
    if(~S_reset_n)
        S_MM_read_data2 <= 32'h0;
    else if(S_MM_rd_pulse)
        case(S_MM_address[7:0])
        8'h20:   S_MM_read_data2 <= wait_to_rx_delay;
        8'h28:   S_MM_read_data2 <= cnt_test;
        8'h2c:   S_MM_read_data2 <= TDD_FDD_p0p1;
        default:S_MM_read_data2 <= 32'h0;
        endcase
end
/*************************************************************************************/
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_MM_read_data3 <= 32'h0;
        else if(S_MM_rd_pulse)
            case(S_MM_address[7:0])
                8'h00:   S_MM_read_data3 <= O_TXNRX_R_counter1;
                8'h04:   S_MM_read_data3 <= O_TXNRX_R_counter2;
                8'h08:   S_MM_read_data3 <= O_TXNRX_R_counter3;
                8'h0c:   S_MM_read_data3 <= O_TXNRX_R_counter4;
                8'h10:   S_MM_read_data3 <= O_TXNRX_R_counter5;
                8'h14:   S_MM_read_data3 <= O_TXNRX_R_counter6;
                8'h18:   S_MM_read_data3 <= O_TXNRX_R_counter7;
                8'h1c:   S_MM_read_data3 <= O_TXNRX_R_counter8;
                8'h20:   S_MM_read_data3 <= O_TXNRX_F_counter1;
                8'h24:   S_MM_read_data3 <= O_TXNRX_F_counter2;
                8'h28:   S_MM_read_data3 <= O_TXNRX_F_counter3;
                8'h2c:   S_MM_read_data3 <= O_TXNRX_F_counter4;
                8'h30:   S_MM_read_data3 <= O_TXNRX_F_counter5;
                8'h34:   S_MM_read_data3 <= O_TXNRX_F_counter6;
                8'h38:   S_MM_read_data3 <= O_TXNRX_F_counter7;
                8'h3c:   S_MM_read_data3 <= O_TXNRX_F_counter8;

                8'h40:   S_MM_read_data3 <= O_ENABLE_R_counter1;
                8'h44:   S_MM_read_data3 <= O_ENABLE_R_counter2;
                8'h48:   S_MM_read_data3 <= O_ENABLE_R_counter3;
                8'h4c:   S_MM_read_data3 <= O_ENABLE_R_counter4;
                8'h50:   S_MM_read_data3 <= O_ENABLE_R_counter5;
                8'h54:   S_MM_read_data3 <= O_ENABLE_R_counter6;
                8'h58:   S_MM_read_data3 <= O_ENABLE_R_counter7;
                8'h5c:   S_MM_read_data3 <= O_ENABLE_R_counter8;
                8'h60:   S_MM_read_data3 <= O_ENABLE_F_counter1;
                8'h64:   S_MM_read_data3 <= O_ENABLE_F_counter2;
                8'h68:   S_MM_read_data3 <= O_ENABLE_F_counter3;
                8'h6c:   S_MM_read_data3 <= O_ENABLE_F_counter4;
                8'h70:   S_MM_read_data3 <= O_ENABLE_F_counter5;
                8'h74:   S_MM_read_data3 <= O_ENABLE_F_counter6;
                8'h78:   S_MM_read_data3 <= O_ENABLE_F_counter7;
                8'h7c:   S_MM_read_data3 <= O_ENABLE_F_counter8;
                
                //8'h80:   S_MM_read_data3 <= {31'd0,O_ch0_cfg_qec_est_ena}            ;
                //8'h84:   S_MM_read_data3 <= {24'd0,O_ch0_cfg_qec_est_tdd_delay}      ;
                //8'h88:   S_MM_read_data3 <= {28'd0,O_ch0_cfg_qec_est_accu_num}       ;
                //8'h8C:   S_MM_read_data3 <= {31'd0,O_ch0_cfg_qec_est_dc_mode}        ;
                //8'h90:   S_MM_read_data3 <= {30'd0,O_ch0_cfg_qec_est_dc_len}         ;
                //8'h94:   S_MM_read_data3 <= {31'd0,O_ch0_cfg_qec_est_gain_delay_mode};
                //8'h98:   S_MM_read_data3 <= {25'd0,O_ch0_cfg_qec_est_gain_delay_len} ;
                //8'h9C:   S_MM_read_data3 <= {30'd0,O_ch0_cfg_qec_info_select}        ;
                //8'hA0:   S_MM_read_data3 <= {31'd0,I_ch0_rpt_qec_flg_est_valid};
                //8'hA4:   S_MM_read_data3 <= {31'd0,I_ch0_rpt_qec_flg_gain_chg} ;
                //8'hA8:   S_MM_read_data3 <= {31'd0,I_ch0_rpt_qec_flg_tdd}      ;
                //8'hAC:   S_MM_read_data3 <= {16'd0,I_ch0_rpt_qec_mag_ratio}    ;
                //8'hB0:   S_MM_read_data3 <= {16'd0,I_ch0_rpt_qec_ph_error}     ;
                //8'hB4:   S_MM_read_data3 <= {24'd0,I_ch0_rpt_qec_dc_remain_q,I_ch0_rpt_qec_dc_remain_i}  ;
                //8'hB8:   S_MM_read_data3 <= {      I_ch0_rpt_qec_info[31:0]}  ;
                //8'hBC:   S_MM_read_data3 <= {12'd0,I_ch0_rpt_qec_power_num,12'd0,I_ch0_rpt_qec_info[35:32]}         ;
                //
                //8'hC0:   S_MM_read_data3 <= {31'd0,O_ch1_cfg_qec_est_ena}            ;
                //8'hC4:   S_MM_read_data3 <= {24'd0,O_ch1_cfg_qec_est_tdd_delay}      ;
                //8'hC8:   S_MM_read_data3 <= {28'd0,O_ch1_cfg_qec_est_accu_num}       ;
                //8'hCC:   S_MM_read_data3 <= {31'd0,O_ch1_cfg_qec_est_dc_mode}        ;
                //8'hD0:   S_MM_read_data3 <= {30'd0,O_ch1_cfg_qec_est_dc_len}         ;
                //8'hD4:   S_MM_read_data3 <= {31'd0,O_ch1_cfg_qec_est_gain_delay_mode};
                //8'hD8:   S_MM_read_data3 <= {25'd0,O_ch1_cfg_qec_est_gain_delay_len} ;
                //8'hDC:   S_MM_read_data3 <= {30'd0,O_ch1_cfg_qec_info_select}        ;
                //8'hE0:   S_MM_read_data3 <= {31'd0,I_ch1_rpt_qec_flg_est_valid};
                //8'hE4:   S_MM_read_data3 <= {31'd0,I_ch1_rpt_qec_flg_gain_chg} ;
                //8'hE8:   S_MM_read_data3 <= {31'd0,I_ch1_rpt_qec_flg_tdd}      ;
                //8'hEC:   S_MM_read_data3 <= {16'd0,I_ch1_rpt_qec_mag_ratio}    ;
                //8'hF0:   S_MM_read_data3 <= {16'd0,I_ch1_rpt_qec_ph_error}     ;
                //8'hF4:   S_MM_read_data3 <= {24'd0,I_ch1_rpt_qec_dc_remain_q,I_ch1_rpt_qec_dc_remain_i}  ;
                //8'hF8:   S_MM_read_data3 <= {      I_ch1_rpt_qec_info[31:0]}  ;
                //8'hFC:   S_MM_read_data3 <= {12'd0,I_ch1_rpt_qec_power_num,12'd0,I_ch1_rpt_qec_info[35:32]}         ;
                default: S_MM_read_data3 <= 32'h0;
            endcase
        else
             S_MM_read_data3 <=S_MM_read_data3;
    end



    always @(*)
    begin
        if(S_address_select4)
            S_MM_read_data <= I_MM_read_data1;
        else if(S_address_select5)
            S_MM_read_data <= I_MM_read_data2;
        else
            case({S_address_select3,S_address_select2,S_address_select1,S_address_select0})
            4'b0001 : S_MM_read_data <= S_MM_read_data0;
            4'b0010 : S_MM_read_data <= S_MM_read_data1;
            4'b0100 : S_MM_read_data <= S_MM_read_data2;
            //4'b1000 : S_MM_read_data <= I_MM_read_data3;
            4'b1000 : S_MM_read_data <= S_MM_read_data3;
            default : S_MM_read_data <= 32'h5555aaaa;
            endcase
    end
/*
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            O_AXI_S0_address    <= 32'd0;
            O_AXI_S0_burstcount <= 11'd0;
        end
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h94) & S_address_select0)
        begin
            O_AXI_S0_address    <= O_HP0_Address_Base + S_MM_write_data[31:0];
            O_AXI_S0_burstcount <= 11'd0;
        end
        else  
        begin
            O_AXI_S0_address    <= O_AXI_S0_address;
            O_AXI_S0_burstcount <= 11'd0;
        end
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            O_AXI_S0_write      <= 1'd0;    
            O_AXI_S0_writedata  <= 32'd0;
        end
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h98) & S_address_select0)
        begin
            O_AXI_S0_write      <= 1'd1;    
            O_AXI_S0_writedata  <= S_MM_write_data[31:0];
        end
        else 
        begin
            O_AXI_S0_write      <= 1'd0;    
            O_AXI_S0_writedata  <= O_AXI_S0_writedata;
        end
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            O_AXI_S0_read    <= 1'd0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h9C) & S_address_select0)
            O_AXI_S0_read    <= 1'd1;
        else 
            O_AXI_S0_read    <= 1'd0;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_Avalon_S0_readdata    <= 32'd0;
        else if(I_AXI_S0_readdatavalid)
            S_Avalon_S0_readdata    <= I_AXI_S0_readdata;
        else 
            S_Avalon_S0_readdata    <= S_Avalon_S0_readdata;
    end
*/    
//    always @(posedge I_sys_clk or negedge S_reset_n)
//    begin
//        if(~S_reset_n)
//            S_fifo_wr_en    <= 1'b0;
//        else 
//            S_fifo_wr_en    <= S_WR_START & (S_counter == 17'd0);
//    end
//
//    always @(posedge I_sys_clk or negedge S_reset_n)
//    begin
//        if(~S_reset_n)
//            S_fifo_wr_data      <= 1'b0;
//        else if (S_WR_START & (S_counter == 17'd0)) 
//            if(S_MSB_Flag)
//                S_fifo_wr_data  <= {S_wr_flag,S_burst_num,S_wr_address,S_wr_data1};
//            else    
//                S_fifo_wr_data  <= {S_wr_data1,S_wr_flag,S_burst_num,S_wr_address};
//    end
//
//sfifo_24w131072d_24w131072d U_SFIFO_24W131072D_24W131072D (
//  .clk(I_sys_clk),                // input wire clk
//  .srst(~S_reset_n),              // input wire srst
//  .din(S_fifo_wr_data),                // input wire [23 : 0] din
//  .wr_en(S_fifo_wr_en),            // input wire wr_en
//  .rd_en(S_fifo_rd_en),            // input wire rd_en
//  .dout(S_fifo_rd_data),              // output wire [23 : 0] dout
//  .full(S_fifo_full),              // output wire full
//  .empty(S_fifo_empty),            // output wire empty
//  .data_count(S_fifo_data_count)  // output wire [17 : 0] data_count
//);
//
//    //assign S_fifo_rd_en = (S_MM_rd_pulse & (S_MM_address[7:0] == 8'hBC) & S_address_select0) ;
//    assign S_fifo_rd_en = (S_MM_rd_pulse & (S_MM_address[7:0] == 8'hBC)) ;
/**************************************************wait_to_rx/rx_to_wait******************************************/
reg rx_to_wait;
reg rx_to_wait_d1;
reg [7:0] cnt_rx_to_wait;
reg rx_to_wait_flag;
always @(posedge I_sys_clk or negedge S_reset_n)
begin
    if(~S_reset_n)
        rx_to_wait <= 0;
    else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h18) & S_address_select2)
        rx_to_wait <= S_MM_write_data[0];
end
always @(posedge I_sys_clk or negedge S_reset_n)
begin
    if(~S_reset_n)
        o_rx_to_wait <= 0;
    else if(cnt_rx_to_wait == 100)
        o_rx_to_wait <= 0;
    else if(!rx_to_wait_d1 && rx_to_wait)
        o_rx_to_wait <= 1;
end
always @(posedge I_sys_clk or negedge S_reset_n)
begin
    if(~S_reset_n)
        cnt_rx_to_wait <= 0;
    else if(cnt_rx_to_wait == 100)
        cnt_rx_to_wait <= 0;
    else if(rx_to_wait_flag)
        cnt_rx_to_wait <= cnt_rx_to_wait + 1;
end
always @(posedge I_sys_clk or negedge S_reset_n)
begin
    if(~S_reset_n)
        rx_to_wait_flag <= 0;
    else if(cnt_rx_to_wait == 100)
        rx_to_wait_flag <= 0;
    else if(!rx_to_wait_d1 && rx_to_wait)
        rx_to_wait_flag <= 1;
end
/*********************************************************************************************/
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            wait_to_rx <= 0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h1c) & S_address_select2)
        begin
            wait_to_rx <= S_MM_write_data[0];
            
        end else
            wait_to_rx <= 1'b0;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            wait_to_rx_delay <= 5000;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h20) & S_address_select2)
        begin
            wait_to_rx_delay <= S_MM_write_data;
        end
    end
    /****************test************/
reg test_flag;
    reg test_flag_d1;
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            test_flag <= 0;
        else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h24) & S_address_select2)
        begin
            test_flag <= S_MM_write_data[0];
        end
    end
reg [31:0] cnt_test;
reg test_start;
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            test_start <= 0;
        else if(S_cnt_flag1)
            test_start <= 0;
        else if(!test_flag_d1 && test_flag)
            test_start <= 1;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            cnt_test <= 0;
        else if(test_flag_d1 && !test_flag)
            cnt_test <= 0;
        else if(test_start)
            cnt_test <= cnt_test + 1;
    end
/******************************Âö³å¿ØÖÆ wait_to_alert ºÍ alert_to_rx***************************/
reg wait_to_rx_buf = 0;
reg [31:0] cnt_wait_to_rx;
reg o_wait_to_rx_flag;
reg S_cnt_flag1;
reg S_cnt_flag2;
always @(posedge I_sys_clk)
begin
    wait_to_rx_buf <= wait_to_rx;
    test_flag_d1 <= test_flag;
    rx_to_wait_d1 <= rx_to_wait;
end
always @(posedge I_sys_clk or negedge S_reset_n)
begin
    if(~S_reset_n)
        S_cnt_flag1 <= 0;
    else if(cnt_wait_to_rx >= (99 + wait_to_rx_delay))
        S_cnt_flag1 <= 1;
    else
        S_cnt_flag1 <= 0;
end
always @(posedge I_sys_clk or negedge S_reset_n)
begin
    if(~S_reset_n)
        o_wait_to_rx <= 0;
    else if(!wait_to_rx_buf && wait_to_rx)
        o_wait_to_rx <= 1;
    else if(cnt_wait_to_rx == 100)
        o_wait_to_rx <= 0;
    else if(S_cnt_flag2)
        o_wait_to_rx <= 0;
    else if(S_cnt_flag1)
        o_wait_to_rx <= 1;
end
always @(posedge I_sys_clk or negedge S_reset_n)
begin
    if(~S_reset_n)
        o_wait_to_rx_flag <= 0;
    else if(!wait_to_rx_buf && wait_to_rx)
        o_wait_to_rx_flag <= 1;
    else if(S_cnt_flag2)
        o_wait_to_rx_flag <= 0;
end
always @(posedge I_sys_clk or negedge S_reset_n)
begin
    if(~S_reset_n)
        S_cnt_flag2 <= 0;
    else if(cnt_wait_to_rx >= (100 + wait_to_rx_delay + 99))
        S_cnt_flag2 <= 1;
    else
        S_cnt_flag2 <= 0;
end
always @(posedge I_sys_clk or negedge S_reset_n)
begin
    if(~S_reset_n)
        cnt_wait_to_rx <= 0;
    else if(S_cnt_flag2)
        cnt_wait_to_rx <= 0;
    else if(o_wait_to_rx_flag)
        cnt_wait_to_rx <= cnt_wait_to_rx + 1;
end
/***********************************************LVDS_TDD/FDD合并后切换时p0/p1使能************************************************/
reg [1:0] TDD_FDD_p0p1;
always @(posedge I_sys_clk or negedge S_reset_n)
begin
    if(~S_reset_n)
        TDD_FDD_p0p1 <= 2'b10;      //默认FDD模式
    else if((O_BBP_MODE[3:0] == 4'b0011) | (O_BBP_MODE[3:0] == 4'b0100))
        TDD_FDD_p0p1 <= 2'b10;
    else if((O_BBP_MODE[3:0] == 4'b1000) | (O_BBP_MODE[3:0] == 4'b1001))
        TDD_FDD_p0p1 <= {~I_TXNRX,~I_TXNRX};
    //else if(S_MM_wr_pulse & (S_MM_address[7:0] == 8'h2c) & S_address_select2)
    //begin
    //    TDD_FDD_p0p1 <= S_MM_write_data[1:0];
    //end
end
assign p1_dir = TDD_FDD_p0p1[1];
assign p0_dir = TDD_FDD_p0p1[0];

endmodule

