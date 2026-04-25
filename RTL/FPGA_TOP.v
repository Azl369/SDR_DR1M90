//`include "define.v"
`timescale 1ns / 1ps
`define CMOS_LVDS 2 
`define ANLOGIC_DR1 1
module FPGA_TOP
    #(
        parameter   BOARD_706_702   =  0
    )
    (
input              I_reset_n                     ,//
input              I_BOARD_CLK                   ,
output             O_SYS_CLK                     ,
input              I_DATA_CLK_P                  ,//AE13
//input              I_DATA_CLK_N                  ,//AF13
input              I_RX_FRAME_P                  ,//AF15
//input              I_RX_FRAME_N                  ,//AG15


// input     [11:0]    S_RX_PDATA12           ,
// output    [11:0]    S_TX_PDATA12          ,


 inout              I_RX_D0_P                     ,//AE12     P1  RX&TX
// inout              I_RX_D0_N                     ,//AF12     P1  RX&TX
 inout              I_RX_D1_P                     ,//AG12     P1  RX&TX
// inout              I_RX_D1_N                     ,//AH12     P1  RX&TX
 inout              I_RX_D2_P                     ,//AJ15     P1  RX&TX
// inout              I_RX_D2_N                     ,//AK15     P1  RX&TX
 inout              I_RX_D3_P                     ,//AE16     P1  RX&TX
// inout              I_RX_D3_N                     ,//AE15     P1  RX&TX
 inout              I_RX_D4_P                     ,//AB12     P1  RX&TX
// inout              I_RX_D4_N                     ,//AC12     P1  RX&TX
 inout              I_RX_D5_P                     ,//AA15     P1  RX&TX
// inout              I_RX_D5_N                     ,//AA14     P1  RX&TX
output              S_FB_CLK,
//output             O_FB_CLK_P                    ,//AD14
//output             O_FB_CLK_N                    ,//AD13
output              S_TX_PFRAME,
// output             O_TX_FRAME_P                  ,//AH14
// output             O_TX_FRAME_N                  ,//AH13
 inout               O_TX_D0_P                     ,//AJ16     P0  RX&TX
// inout               O_TX_D0_N                     ,//AK16     P0  RX&TX
 inout               O_TX_D1_P                     ,//AD16     P0  RX&TX
// inout               O_TX_D1_N                     ,//AD15     P0  RX&TX
 inout               O_TX_D2_P                     ,//AH17     P0  RX&TX
// inout               O_TX_D2_N                     ,//AH16     P0  RX&TX
 inout               O_TX_D3_P                     ,//AC14     P0  RX&TX
// inout               O_TX_D3_N                     ,//AC13     P0  RX&TX
 inout               O_TX_D4_P                     ,//AF18     P0  RX&TX
// inout               O_TX_D4_N                     ,//AF17     P0  RX&TX
 inout               O_TX_D5_P                     ,//AB15     P0  RX&TX
// inout               O_TX_D5_N                     ,//AB14     P0  RX&TX
input              I_CTRL_OUT0                   ,//AG26
input              I_CTRL_OUT1                   ,//AG27
input              I_CTRL_OUT2                   ,//AH28
input              I_CTRL_OUT3                   ,//AH29
input              I_CTRL_OUT4                   ,//AK27
input              I_CTRL_OUT5                   ,//AK28
input              I_CTRL_OUT6                   ,//AJ26
input              I_CTRL_OUT7                   ,//AK26
output             O_CTRL_IN0                    ,//AF30
output             O_CTRL_IN1                    ,//AG30
output             O_CTRL_IN2                    ,//AF29
output             O_CTRL_IN3                    ,//AG29
output             O_ENABLE                      ,//AE18
output             O_TXNRX                       ,//AE17
output             O_EN_AGC                      ,//AH26
output             O_SYNC_IN                     ,//AH27
output             O_RESETB                      ,//AD25
//input            I_CLK_OUT                     ,//AG17
output             O_CLK_OUT                     ,//AG17
output             O_SPI_DI                      ,//AJ28
input              I_SPI_DO                      ,//AJ29
output             O_SPI_ENB                     ,//AJ30
output             O_SPI_CLK                     ,//AK30
              
output             O_SPI_0_io0_i                 ,
input              I_SPI_0_io0_o                 ,
input              I_SPI_0_io0_t                 ,
output             O_SPI_0_io1_i                 ,
input              I_SPI_0_io1_o                 ,
input              I_SPI_0_io1_t                 ,
output             O_SPI_0_sck_i                 ,
input              I_SPI_0_sck_o                 ,
input              I_SPI_0_sck_t                 ,
input              I_SPI_0_ss1_o                 ,
input              I_SPI_0_ss2_o                 ,
output             O_SPI_0_ss_i                  ,
input              I_SPI_0_ss_o                  ,
input              I_SPI_0_ss_t                  ,

input    [31:0]    I_M_AVALON_address            ,
input    [3:0]     I_M_AVALON_byteenable         ,
input              I_M_AVALON_read               ,
output   [31:0]    O_M_AVALON_readdata           ,
output             O_M_AVALON_readdatavalid      ,
output   [1:0]     O_M_AVALON_response           ,
output             O_M_AVALON_waitrequest        ,
input              I_M_AVALON_write              ,
input    [31:0]    I_M_AVALON_writedata          ,
output             O_M_AVALON_writeresponsevalid ,

output   [31:0]    O_S00_AXI_araddr              ,      
output   [1:0]     O_S00_AXI_arburst             ,           
output   [3:0]     O_S00_AXI_arcache             ,           
output   [5:0]     O_S00_AXI_arid                ,        
output   [3:0]     O_S00_AXI_arlen               ,         
output   [1:0]     O_S00_AXI_arlock              ,          
output   [2:0]     O_S00_AXI_arprot              ,          
output   [3:0]     O_S00_AXI_arqos               ,         
input              I_S00_AXI_arready             ,           
output   [3:0]     O_S00_AXI_arregion            ,            
output   [2:0]     O_S00_AXI_arsize              ,          
output   [0:0]     O_S00_AXI_aruser              ,          
output             O_S00_AXI_arvalid             ,           
(* mark_debug = "true" *) output   [31:0]    O_S00_AXI_awaddr              ,          
output   [1:0]     O_S00_AXI_awburst             ,           
output   [3:0]     O_S00_AXI_awcache             ,           
output   [5:0]     O_S00_AXI_awid                ,        
output   [3:0]     O_S00_AXI_awlen               ,         
output   [1:0]     O_S00_AXI_awlock              ,          
output   [2:0]     O_S00_AXI_awprot              ,          
output   [3:0]     O_S00_AXI_awqos               ,         
(* mark_debug = "true" *) input              I_S00_AXI_awready             ,           
output   [3:0]     O_S00_AXI_awregion            ,            
output   [2:0]     O_S00_AXI_awsize              ,          
output   [0:0]     O_S00_AXI_awuser              ,          
output             O_S00_AXI_awvalid             ,           
input    [5:0]     I_S00_AXI_bid                 ,       
(* mark_debug = "true" *) output             O_S00_AXI_bready              ,          
(* mark_debug = "true" *) input    [1:0]     I_S00_AXI_bresp               ,         
(* mark_debug = "true" *) input              I_S00_AXI_bvalid              ,          
input    [63:0]    I_S00_AXI_rdata               ,         
input    [5:0]     I_S00_AXI_rid                 ,       
input              I_S00_AXI_rlast               ,         
output             O_S00_AXI_rready              ,          
input    [1:0]     I_S00_AXI_rresp               ,         
input    [0:0]     I_S00_AXI_ruser               ,         
input              I_S00_AXI_rvalid              ,          
(* mark_debug = "true" *) output   [63:0]    O_S00_AXI_wdata               ,  
output   [5:0]     O_S00_AXI_wid                 ,       
(* mark_debug = "true" *) output             O_S00_AXI_wlast               ,         
(* mark_debug = "true" *) input              I_S00_AXI_wready              ,          
(* mark_debug = "true" *) output   [7:0]     O_S00_AXI_wstrb               ,         
output   [0:0]     O_S00_AXI_wuser               ,         
(* mark_debug = "true" *) output             O_S00_AXI_wvalid                          
    );

parameter        CMOS_LVDS   = `CMOS_LVDS ;         //0:CMOS_0125A   1:CMOS_67   2:LVDS_3489  4:BC

wire             S_F_SPI_EN            ;
wire             S_F_SPI_CLK           ;
wire             S_F_SPI_MOSI          ;
wire             S_F_SPI_SOMI          ;
wire    [2:0]    S_SPI_SEL             ;

wire             S_DATA_CLK_D          ;
(* keep = "true"*)wire             S_DATA_CLK_D0         ;
wire             S_DATA_CLK_D1         ;
wire             S_QEC_CLK             ;
wire             S_DLY_CLK             ;
wire             S_FIR_CLK             ;

wire             S_data_clk_lock       ;
wire             S_sys_clk_lock        ;

wire             S_MM_wr_pulse         ;
wire             S_MM_rd_pulse         ;
wire    [31:0]   S_MM_address          ;
wire    [31:0]   S_MM_write_data       ;
wire    [31:0]   S_MM_read_data1       ;
wire    [31:0]   S_MM_read_data2       ;
wire    [31:0]   S_MM_read_data3       ;

wire             S_RESETB_FP           ;
wire             S_RESETB_QEC          ;
wire    [7:0]    S_AD_PIN_CTRL         ;

wire    [11:0]   S_RX_PDATA12          ;
wire    [11:0]   S_RX_PDATA12_1        ;
wire             S_RX_PFRAME           ;
wire             S_RX_PCLK             ;
//wire             S_FB_CLK              ;
wire             S_lvds_cap_rst_n      ;
wire             S_lvds_cap_en         ;
wire             S_lvds_cap_clr        ;
wire    [11:0]   S_lvds_cap_rd_addr    ;
wire    [31:0]   S_lvds_cap_status     ;
wire    [31:0]   S_lvds_cap_data       ;

wire   [31:0]    Dbg_tx_hp0_base       ;
wire   [ 7:0]    Dbg_tx_hp0_burst_len  ;
wire   [31:0]    Dbg_tx_hp0_wr_len     ;
wire             Dbg_tx_trig_restart   ;
wire             Dbg_tx_dac_source     ;
wire   [ 3:0]    Dbg_tx_dac_control    ;
wire   [11:0]    Dbg_rx_lvds_data      ;
wire   [11:0]    Dbg_rx_lvds_data_1    ;
wire             Dbg_rx_lvds_frame     ;
wire             Dbg_rx_lvds_clk       ;

wire    [11:0]   S_TX_PDATA12          ;
wire             swap_port_sel       ;



wire    [11:0]   S_TX_PDATA12_1        ;
wire    [23:0]   S_TX_PDATA24          ;
//wire             S_TX_PFRAME           ;
wire             S_TX_PFRAME_1         ;

wire             S_burst_rx_control    ;
wire    [2:0]    S_prbs_start          ;
wire    [31:0]   S_prbs_error_counter1 ;
wire    [ 1:0]   S_ch0_check_status    ;
wire    [16:0]   S_ch0_matched_counter ;
wire    [ 1:0]   S_ch1_check_status    ;
wire    [16:0]   S_ch1_matched_counter ;
wire    [31:0]   S_prbs_error_counter3 ;

wire    [7:0]    S_rd_data_count       ;
wire    [7:0]    S_wr_data_count       ;
wire    [3:0]    S_adc_control         ;
wire    [3:0]    S_dac_control         ;
wire             S_dac_source          ;
wire    [1:0]    S_CLK_EDGE_SEL        ;
wire    [3:0]    S_BBP_MODE            ;
wire    [1:0]    S_adc_chan_sel        ;
wire    [1:0]    S_dac_chan_sel        ;
wire             S_adc_fifo_reset      ;
wire             S_rx_fir_bypsss       ;
wire             S_tx_fir_bypsss       ;
wire             S_txfir_sel           ;

wire   [15:0]    S_adc_data_i          ;
wire   [15:0]    S_adc_data_q          ;
wire             S_adc_data_en         ;
wire             S_data_ch0_ch1        ;

wire   [11:0]    S_adc_dbg_p0_data_i   ;
wire   [11:0]    S_adc_dbg_p0_data_q   ;
wire   [31:0]    S_adc_dbg_iq_pack     ;

wire             S_ch_data_en        ;
wire   [11:0]    S_ch0_out_i           ;
wire   [11:0]    S_ch0_out_q           ;
wire   [11:0]    S_ch1_out_i           ;
wire   [11:0]    S_ch1_out_q           ;
wire   [11:0]    S_ch0_in_i            ;
wire   [11:0]    S_ch0_in_q            ;
wire   [11:0]    S_ch1_in_i            ;
wire   [11:0]    S_ch1_in_q            ;

wire   [ 1: 0]      S_clk_sel               ;
reg                 S_enable_1d               ;
reg                 S_enable_2d               ;
reg                 S_enable_3d               ;
reg                 S_wait_to_alert_1d        ;
reg                 S_wait_to_alert_2d        ;
wire                S_enable_r                ;
wire                S_enable_f                ;
reg                 S_agc_en                  ;
wire                S_agc_ena_fsm               ;
wire                S_ch0_cfg_dc_tracking_ena       ;
wire   [ 1: 0]      S_ch0_cfg_acc_num               ;
wire   [ 7: 0]      S_ch0_cfg_fast_settle_num       ;
wire   [ 3: 0]      S_ch0_cfg_fast_settle_coeff     ;
wire   [ 3: 0]      S_ch0_cfg_slow_settle_coeff     ;
wire                S_ch0_cfg_read_dc_result        ;
wire   [13: 0]      S_ch0_rpt_dc_result_i           ;
wire   [13: 0]      S_ch0_rpt_dc_result_q           ;
wire                S_ch0_rpt_dc_tracking_state     ;
wire   [7:0]        S_ch0_cfg_slow_settle_num       ;
wire                S_ch0_dc_fast_slow_restart_en   ;
wire   [15:0]       S_ch0_dc_i_th                   ;
wire   [15:0]       S_ch0_dc_q_th                   ;
wire   [7:0]        S_ch0_vio_cnt_th                ;
wire   [7:0]        S_ch0_vio_cnt_rpt               ;
wire                S_ch1_cfg_dc_tracking_ena       ;
wire   [ 1: 0]      S_ch1_cfg_acc_num               ;
wire   [ 7: 0]      S_ch1_cfg_fast_settle_num       ;
wire   [ 3: 0]      S_ch1_cfg_fast_settle_coeff     ;
wire   [ 3: 0]      S_ch1_cfg_slow_settle_coeff     ;
wire                S_ch1_cfg_read_dc_result        ;
wire   [13: 0]      S_ch1_rpt_dc_result_i           ;
wire   [13: 0]      S_ch1_rpt_dc_result_q           ;
wire                S_ch1_rpt_dc_tracking_state     ;
wire   [7:0]        S_ch1_cfg_slow_settle_num       ;
wire                S_ch1_dc_fast_slow_restart_en   ;
wire   [15:0]       S_ch1_dc_i_th                   ;
wire   [15:0]       S_ch1_dc_q_th                   ;
wire   [7:0]        S_ch1_vio_cnt_th                ;
wire   [7:0]        S_ch1_vio_cnt_rpt               ;

wire                S_start_p                       ;
wire                S_start_p_QEC_CLK               ;
wire                S_phase_det_finish_QEC_CLK      ;
wire   [11:0]       S_cos_k                ;
wire   [11:0]       S_sin_k                ;
wire   [15:0]       S_phase_det_len                 ;
wire   [23:0]       S_ch0_res_i; 
wire   [23:0]       S_ch0_res_q; 
wire   [23:0]       S_ch1_res_i; 
wire   [23:0]       S_ch1_res_q; 

wire             S_dac_ready           ;
wire   [15:0]    S_dac_data_i          ;
wire   [15:0]    S_dac_data_q          ;
wire             S_dac_data_en         ;
wire   [15:0]    S_dac_data1_i         ;
wire   [15:0]    S_dac_data1_q         ;
wire             S_dac_data1_en        ;
wire   [15:0]    S_dac_data2_i         ;
wire   [15:0]    S_dac_data2_q         ;
wire             S_dac_data2_en        ;

wire   [ 2:0]    S_chip0_RX1_DATA_SEL           ;
wire   [ 2:0]    S_chip0_RX2_DATA_SEL           ;
wire   [13:0]    S_reg_fft_cnt           ;
wire   [31:0]    S_A_ch0_ch1_phase_diff         ;

wire   [1:0]     S_rxdata2txbuff_en    ;
(* mark_debug = "true" *) wire   [1:0]     S_trig_restart        ;
wire   [31:0]    S_tx_bram_throd       ;

wire             S_FB_CLK_EN           ;
wire             S_TX_FRAME_EN         ;
wire   [15:0]    S_prbs_seq_Q_key      ;

wire   [ 1:0]    S_TDD_Control         ;
wire   [31:0]    S_period_counter      ;
wire   [31:0]    S_TXNRX_R_counter1    ;
wire   [31:0]    S_TXNRX_R_counter2    ;
wire   [31:0]    S_TXNRX_R_counter3    ;
wire   [31:0]    S_TXNRX_R_counter4    ;
wire   [31:0]    S_TXNRX_R_counter5    ;
wire   [31:0]    S_TXNRX_R_counter6    ;
wire   [31:0]    S_TXNRX_R_counter7    ;
wire   [31:0]    S_TXNRX_R_counter8    ;
wire   [31:0]    S_TXNRX_F_counter1    ;
wire   [31:0]    S_TXNRX_F_counter2    ;
wire   [31:0]    S_TXNRX_F_counter3    ;
wire   [31:0]    S_TXNRX_F_counter4    ;
wire   [31:0]    S_TXNRX_F_counter5    ;
wire   [31:0]    S_TXNRX_F_counter6    ;
wire   [31:0]    S_TXNRX_F_counter7    ;
wire   [31:0]    S_TXNRX_F_counter8    ;
wire   [31:0]    S_ENABLE_R_counter1   ;
wire   [31:0]    S_ENABLE_R_counter2   ;
wire   [31:0]    S_ENABLE_R_counter3   ;
wire   [31:0]    S_ENABLE_R_counter4   ;
wire   [31:0]    S_ENABLE_R_counter5   ;
wire   [31:0]    S_ENABLE_R_counter6   ;
wire   [31:0]    S_ENABLE_R_counter7   ;
wire   [31:0]    S_ENABLE_R_counter8   ;
wire   [31:0]    S_ENABLE_F_counter1   ;
wire   [31:0]    S_ENABLE_F_counter2   ;
wire   [31:0]    S_ENABLE_F_counter3   ;
wire   [31:0]    S_ENABLE_F_counter4   ;
wire   [31:0]    S_ENABLE_F_counter5   ;
wire   [31:0]    S_ENABLE_F_counter6   ;
wire   [31:0]    S_ENABLE_F_counter7   ;
wire   [31:0]    S_ENABLE_F_counter8   ;

wire   [ 1:0]    S_ensm_pin_control_rx ;
wire   [ 1:0]    S_ensm_pin_control_tx ;

wire   [0 :0]    S_data_out_i_en       ;
wire   [0 :0]    S_data_out_q_en       ;
wire   [15:0]    S_data_out_i          ;
wire   [15:0]    S_data_out_q          ;


wire   [31:0]    Dbg_axi_araddr        ;
wire             Dbg_axi_arvalid       ;
wire             Dbg_axi_arready       ;
wire   [63:0]    Dbg_axi_rdata         ;
wire             Dbg_axi_rvalid        ;
wire             Dbg_axi_rready        ;
wire             Dbg_axi_rlast         ;

wire   [3:0]     S_test                ;

wire             S_RESETB_TRACK           ;
wire   [ 0:0 ]   S_ch0_cfg_qec_est_ena                            ;
wire   [ 7:0 ]   S_ch0_cfg_qec_est_tdd_delay                      ;
wire   [ 3:0 ]   S_ch0_cfg_qec_est_accu_num                       ;
wire   [ 0:0 ]   S_ch0_cfg_qec_est_dc_mode                        ;
wire   [ 1:0 ]   S_ch0_cfg_qec_est_dc_len                         ;
wire   [ 0:0 ]   S_ch0_cfg_qec_est_gain_delay_mode                ;
wire   [ 6:0 ]   S_ch0_cfg_qec_est_gain_delay_len                 ;
wire   [ 1:0 ]   S_ch0_cfg_qec_info_select                        ;
wire   [ 0:0 ]   S_ch0_rpt_qec_flg_est_valid                      ;
wire   [ 0:0 ]   S_ch0_rpt_qec_flg_gain_chg                       ;
wire   [ 0:0 ]   S_ch0_rpt_qec_flg_tdd                            ;
wire   [15:0 ]   S_ch0_rpt_qec_mag_ratio                          ;
wire   [15:0 ]   S_ch0_rpt_qec_ph_error                           ;
wire   [ 3:0 ]   S_ch0_rpt_qec_dc_remain_i                        ;
wire   [ 3:0 ]   S_ch0_rpt_qec_dc_remain_q                        ;
wire   [35:0 ]   S_ch0_rpt_qec_info                               ;
wire   [ 3:0 ]   S_ch0_rpt_qec_power_num                          ;

wire   [ 0:0 ]   S_ch1_cfg_qec_est_ena                            ;
wire   [ 7:0 ]   S_ch1_cfg_qec_est_tdd_delay                      ;
wire   [ 3:0 ]   S_ch1_cfg_qec_est_accu_num                       ;
wire   [ 0:0 ]   S_ch1_cfg_qec_est_dc_mode                        ;
wire   [ 1:0 ]   S_ch1_cfg_qec_est_dc_len                         ;
wire   [ 0:0 ]   S_ch1_cfg_qec_est_gain_delay_mode                ;
wire   [ 6:0 ]   S_ch1_cfg_qec_est_gain_delay_len                 ;
wire   [ 1:0 ]   S_ch1_cfg_qec_info_select                        ;
wire   [ 0:0 ]   S_ch1_rpt_qec_flg_est_valid                      ;
wire   [ 0:0 ]   S_ch1_rpt_qec_flg_gain_chg                       ;
wire   [ 0:0 ]   S_ch1_rpt_qec_flg_tdd                            ;
wire   [15:0 ]   S_ch1_rpt_qec_mag_ratio                          ;
wire   [15:0 ]   S_ch1_rpt_qec_ph_error                           ;
wire   [ 3:0 ]   S_ch1_rpt_qec_dc_remain_i                        ;
wire   [ 3:0 ]   S_ch1_rpt_qec_dc_remain_q                        ;
wire   [35:0 ]   S_ch1_rpt_qec_info                               ;
wire   [ 3:0 ]   S_ch1_rpt_qec_power_num                          ;

wire   [31:0]    S_HP0_Address_Base    ; 
(* mark_debug = "true" *) wire   [31:0]    S_HP0_Address_Base1   ;
(* mark_debug = "true" *) wire   [ 7:0]    S_HP0_BURST_LEN       ; 
wire   [31:0]    S_HP0_WR_LEN          ;
(* mark_debug = "true" *) wire   [31:0]    S_HP0_WR_LEN1         ;

(* mark_debug = "true" *) wire             S_fifo64_read_en      ;
(* mark_debug = "true" *) wire   [63:0]    S_fifo64_read_data    ;
(* mark_debug = "true" *) wire             S_fifo64_read_data_en ;
(* mark_debug = "true" *) wire   [10:0]    S_fifo64_data_rx_count;

wire   [63:0]    S_dac_data3           ;
wire             S_dac_data3_en        ;
wire   [10:0]    S_fifo64_data_tx_count;

wire  [31:0]     S_AXI_S0_address      ;
wire  [10:0]     S_AXI_S0_burstcount   ;
wire             S_AXI_S0_read         ;
wire  [31:0]     S_AXI_S0_readdata     ;
wire             S_AXI_S0_readdatavalid;
wire             S_AXI_S0_write        ;
wire  [31:0]     S_AXI_S0_writedata    ;

wire   [15:0]    S_tx_qec_data_out_i   ;
wire   [15:0]    S_tx_qec_data_out_q   ;
wire   [15:0]    S_tx_qec_data_in_i    ;
wire   [15:0]    S_tx_qec_data_in_q    ;
wire   [15:0]    S_rx_qec_data_out_i   ;
wire   [15:0]    S_rx_qec_data_out_q   ;
wire   [15:0]    S_rx_qec_data_in_i    ;
wire   [15:0]    S_rx_qec_data_in_q    ;

wire    [4:0]    S_CNTVALUEIN1         ;
wire    [4:0]    S_CNTVALUEOUT1        ;
wire    [4:0]    S_CNTVALUEIN2         ;
wire    [4:0]    S_CNTVALUEOUT2        ;

(* mark_debug = "true" *) wire    [8:0]    S_burst_state         ;
wire o_wait_to_rx;                                      //djy
wire o_rx_to_wait;                                      //djy
wire    S_BBP_MODE12  = (S_BBP_MODE == 4'b001) | (S_BBP_MODE == 4'b010);
wire    S_BBP_MODE012 = (S_BBP_MODE == 4'b000) | (S_BBP_MODE == 4'b001) | (S_BBP_MODE == 4'b010);
wire    S_BBP_MODE34  = (S_BBP_MODE == 4'b011) | (S_BBP_MODE == 4'b100);
wire    S_BBP_MODE5   = (S_BBP_MODE == 4'b101);
wire    S_BBP_MODE7   = (S_BBP_MODE == 4'b111);
wire    S_BBP_MODEBC  = (S_BBP_MODE == 4'b1011) | (S_BBP_MODE == 4'b1100);


assign  O_CTRL_IN0    = S_AD_PIN_CTRL[0];
assign  O_CTRL_IN1    = S_AD_PIN_CTRL[1];
assign  O_CTRL_IN2    = S_AD_PIN_CTRL[2];
assign  O_CTRL_IN3    = S_AD_PIN_CTRL[3];
//assign  O_ENABLE      = S_AD_PIN_CTRL[4] | S_ensm_pin_control_rx[1] | S_ensm_pin_control_tx[1];                                  //djy
assign  O_ENABLE      = S_AD_PIN_CTRL[4] | S_ensm_pin_control_rx[1] | S_ensm_pin_control_tx[1] | o_wait_to_rx | o_rx_to_wait;      //djy
assign  O_TXNRX       = S_AD_PIN_CTRL[5] | S_ensm_pin_control_rx[0] | S_ensm_pin_control_tx[0];
assign  O_EN_AGC      = S_AD_PIN_CTRL[6];
//assign  O_SYNC_IN     = S_AD_PIN_CTRL[7];
assign  O_SYNC_IN     = 1'bz;

assign  O_SPI_ENB     = S_F_SPI_EN ;
assign  O_SPI_CLK     = S_F_SPI_CLK ;
assign  O_SPI_DI      = S_F_SPI_MOSI ;
assign  O_SPI_0_io1_i = 1'b0 ;

assign  S_dac_data_i  = S_adc_data_i ;
assign  S_dac_data_q  = S_adc_data_q ;
assign  S_dac_data_en = S_adc_data_en;

assign  Dbg_tx_hp0_base       = S_HP0_Address_Base;
assign  Dbg_tx_hp0_burst_len  = S_HP0_BURST_LEN;
assign  Dbg_tx_hp0_wr_len     = S_HP0_WR_LEN;
assign  Dbg_tx_trig_restart   = S_trig_restart[1];
assign  Dbg_tx_dac_source     = S_dac_source;
assign  Dbg_tx_dac_control    = S_dac_control;
assign  Dbg_rx_lvds_data      = S_RX_PDATA12;
assign  Dbg_rx_lvds_data_1    = S_RX_PDATA12_1;
assign  Dbg_rx_lvds_frame     = S_RX_PFRAME;
assign  Dbg_rx_lvds_clk       = S_RX_PCLK;
assign  S_adc_dbg_iq_pack   = {8'h00, S_adc_dbg_p0_data_q, S_adc_dbg_p0_data_i};

assign  Dbg_axi_araddr   = O_S00_AXI_araddr;
assign  Dbg_axi_arvalid  = O_S00_AXI_arvalid;
assign  Dbg_axi_arready  = I_S00_AXI_arready;
assign  Dbg_axi_rdata    = I_S00_AXI_rdata;
assign  Dbg_axi_rvalid   = I_S00_AXI_rvalid;
assign  Dbg_axi_rready   = O_S00_AXI_rready;
assign  Dbg_axi_rlast    = I_S00_AXI_rlast;
wire p0_dir_sel;
wire p1_dir_sel;


//ChipWatcher_0 chipwatcher(
//  .clk    (S_DATA_CLK_D0      ),  // ← 用 LVDS 数据时钟！
//  .probe0 (S_RX_PDATA12       ),  // 12bit RX port1
//  .probe1 (S_RX_PDATA12_1     ),  // 12bit RX port0 (2R2T第二路)
//  .probe2 ({S_RX_PFRAME,
//            O_TXNRX}          ),   // frame sync + TDD方向
//            .probe3(p1_dir_sel),
//            .probe4(p0_dir_sel)
//);
// LVDS_RX_Capture #(
//     .DATA_W(12),
//     .ADDR_W(12),
//     .PACK_MODE(5) // decode AD9361 LVDS stream and pack frame-aligned 64-bit IQ words
// ) U_LVDS_RX_Capture (
//     .I_sys_clk                     (O_SYS_CLK                                ),
//     .I_sys_rst_n                   (S_RESETB_FP                              ),
//     .I_cap_rst_n_cfg               (S_lvds_cap_rst_n                         ),
//     .I_cap_en_cfg                  (S_lvds_cap_en                            ),
//     .I_cap_clr_cfg                 (S_lvds_cap_clr                           ),
//     .I_rd_addr_cfg                 (S_lvds_cap_rd_addr                       ),
//     .O_cap_status                  (S_lvds_cap_status                        ),
//     .O_cap_data                    (S_lvds_cap_data                          ),
//     .I_data_clk                    (S_DATA_CLK_D0                            ),
//     .I_frame                       (S_RX_PFRAME                              ),
//     .I_swap_port_sel               (swap_port_sel                            ),
//     .I_data                        (S_RX_PDATA12                             )
// );

assign  O_CLK_OUT     = 1'bz;
wire p0_dir;
wire p1_dir;


assign p0_dir_sel = swap_port_sel ? p1_dir : p0_dir;
assign p1_dir_sel = swap_port_sel ? p0_dir : p1_dir;


generate
if(CMOS_LVDS == 0)
begin : CMOS_0125A
//==================================================RX===============================================
//==================================================RX===============================================
//==================================================RX===============================================
assign   S_RX_PDATA12  = {I_RX_D5_P,I_RX_D5_N,I_RX_D4_P,I_RX_D4_N,I_RX_D3_P,I_RX_D3_N,I_RX_D2_P,I_RX_D2_N,I_RX_D1_P,I_RX_D1_N,I_RX_D0_P,I_RX_D0_N};
assign   S_RX_PFRAME   = I_RX_FRAME_P;
assign   S_RX_PCLK     = I_DATA_CLK_P;

assign   I_RX_D5_P     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[11] : 1'bz;  
assign   I_RX_D5_N     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[10] : 1'bz;  
assign   I_RX_D4_P     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[9 ] : 1'bz; 
assign   I_RX_D4_N     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[8 ] : 1'bz; 
assign   I_RX_D3_P     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[7 ] : 1'bz; 
assign   I_RX_D3_N     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[6 ] : 1'bz; 
assign   I_RX_D2_P     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[5 ] : 1'bz; 
assign   I_RX_D2_N     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[4 ] : 1'bz; 
assign   I_RX_D1_P     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[3 ] : 1'bz; 
assign   I_RX_D1_N     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[2 ] : 1'bz; 
assign   I_RX_D0_P     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[1 ] : 1'bz; 
assign   I_RX_D0_N     = (S_BBP_MODE12 & O_TXNRX) ? S_TX_PDATA12_1[0 ] : 1'bz; 
//==================================================TX===============================================
//==================================================TX===============================================
//==================================================TX===============================================
assign   O_TX_D5_P     = S_TX_PDATA12[11];
assign   O_TX_D5_N     = S_TX_PDATA12[10];
assign   O_TX_D4_P     = S_TX_PDATA12[9 ];
assign   O_TX_D4_N     = S_TX_PDATA12[8 ];
assign   O_TX_D3_P     = S_TX_PDATA12[7 ];
assign   O_TX_D3_N     = S_TX_PDATA12[6 ];
assign   O_TX_D2_P     = S_TX_PDATA12[5 ];
assign   O_TX_D2_N     = S_TX_PDATA12[4 ];
assign   O_TX_D1_P     = S_TX_PDATA12[3 ];
assign   O_TX_D1_N     = S_TX_PDATA12[2 ];
assign   O_TX_D0_P     = S_TX_PDATA12[1 ];
assign   O_TX_D0_N     = S_TX_PDATA12[0 ];

//assign   O_TX_D5_P     = S_TX_PDATA12_1[11];  //Only for MODE=1/2 Sim
//assign   O_TX_D5_N     = S_TX_PDATA12_1[10];  //Only for MODE=1/2 Sim
//assign   O_TX_D4_P     = S_TX_PDATA12_1[9 ];  //Only for MODE=1/2 Sim
//assign   O_TX_D4_N     = S_TX_PDATA12_1[8 ];  //Only for MODE=1/2 Sim
//assign   O_TX_D3_P     = S_TX_PDATA12_1[7 ];  //Only for MODE=1/2 Sim
//assign   O_TX_D3_N     = S_TX_PDATA12_1[6 ];  //Only for MODE=1/2 Sim
//assign   O_TX_D2_P     = S_TX_PDATA12_1[5 ];  //Only for MODE=1/2 Sim
//assign   O_TX_D2_N     = S_TX_PDATA12_1[4 ];  //Only for MODE=1/2 Sim
//assign   O_TX_D1_P     = S_TX_PDATA12_1[3 ];  //Only for MODE=1/2 Sim
//assign   O_TX_D1_N     = S_TX_PDATA12_1[2 ];  //Only for MODE=1/2 Sim
//assign   O_TX_D0_P     = S_TX_PDATA12_1[1 ];  //Only for MODE=1/2 Sim
//assign   O_TX_D0_N     = S_TX_PDATA12_1[0 ];  //Only for MODE=1/2 Sim


assign   O_TX_FRAME_P  = S_TX_PFRAME     ; 
assign   O_TX_FRAME_N  = 1'b0            ;
assign   O_FB_CLK_P    = S_FB_CLK        ;  
assign   O_FB_CLK_N    = 1'b0            ;
end
else if(CMOS_LVDS == 1)
begin : CMOS_67
//==================================================RX===============================================
//==================================================RX===============================================
//==================================================RX===============================================
assign   S_RX_PDATA12    = {I_RX_D5_P,I_RX_D5_N,I_RX_D4_P,I_RX_D4_N,I_RX_D3_P,I_RX_D3_N,I_RX_D2_P,I_RX_D2_N,I_RX_D1_P,I_RX_D1_N,I_RX_D0_P,I_RX_D0_N};
assign   S_RX_PDATA12_1  = {O_TX_D5_P,O_TX_D5_N,O_TX_D4_P,O_TX_D4_N,O_TX_D3_P,O_TX_D3_N,O_TX_D2_P,O_TX_D2_N,O_TX_D1_P,O_TX_D1_N,O_TX_D0_P,O_TX_D0_N};
assign   S_RX_PFRAME     = I_RX_FRAME_P;
assign   S_RX_PCLK       = I_DATA_CLK_P;

//==================================================TX===============================================
//==================================================TX===============================================
//==================================================TX===============================================
assign   I_RX_D5_P       = O_TXNRX ? S_TX_PDATA24[   11] : 1'bz;  
assign   I_RX_D5_N       = O_TXNRX ? S_TX_PDATA24[   10] : 1'bz;  
assign   I_RX_D4_P       = O_TXNRX ? S_TX_PDATA24[   9 ] : 1'bz; 
assign   I_RX_D4_N       = O_TXNRX ? S_TX_PDATA24[   8 ] : 1'bz; 
assign   I_RX_D3_P       = O_TXNRX ? S_TX_PDATA24[   7 ] : 1'bz; 
assign   I_RX_D3_N       = O_TXNRX ? S_TX_PDATA24[   6 ] : 1'bz; 
assign   I_RX_D2_P       = O_TXNRX ? S_TX_PDATA24[   5 ] : 1'bz; 
assign   I_RX_D2_N       = O_TXNRX ? S_TX_PDATA24[   4 ] : 1'bz; 
assign   I_RX_D1_P       = O_TXNRX ? S_TX_PDATA24[   3 ] : 1'bz; 
assign   I_RX_D1_N       = O_TXNRX ? S_TX_PDATA24[   2 ] : 1'bz; 
assign   I_RX_D0_P       = O_TXNRX ? S_TX_PDATA24[   1 ] : 1'bz; 
assign   I_RX_D0_N       = O_TXNRX ? S_TX_PDATA24[   0 ] : 1'bz; 
//
assign   O_TX_D5_P       = O_TXNRX ? S_TX_PDATA24[12+11] : 1'bz;
assign   O_TX_D5_N       = O_TXNRX ? S_TX_PDATA24[12+10] : 1'bz;
assign   O_TX_D4_P       = O_TXNRX ? S_TX_PDATA24[12+9 ] : 1'bz;
assign   O_TX_D4_N       = O_TXNRX ? S_TX_PDATA24[12+8 ] : 1'bz;
assign   O_TX_D3_P       = O_TXNRX ? S_TX_PDATA24[12+7 ] : 1'bz;
assign   O_TX_D3_N       = O_TXNRX ? S_TX_PDATA24[12+6 ] : 1'bz;
assign   O_TX_D2_P       = O_TXNRX ? S_TX_PDATA24[12+5 ] : 1'bz;
assign   O_TX_D2_N       = O_TXNRX ? S_TX_PDATA24[12+4 ] : 1'bz;
assign   O_TX_D1_P       = O_TXNRX ? S_TX_PDATA24[12+3 ] : 1'bz;
assign   O_TX_D1_N       = O_TXNRX ? S_TX_PDATA24[12+2 ] : 1'bz;
assign   O_TX_D0_P       = O_TXNRX ? S_TX_PDATA24[12+1 ] : 1'bz;
assign   O_TX_D0_N       = O_TXNRX ? S_TX_PDATA24[12+0 ] : 1'bz;

assign   O_TX_FRAME_P    = S_TX_PFRAME     ; 
assign   O_TX_FRAME_N    = 1'b0            ;
assign   O_FB_CLK_P      = S_FB_CLK        ;  
assign   O_FB_CLK_N      = 1'b0            ;
end
else if(CMOS_LVDS == 2)
begin : LVDS_3489
//==================================================RX===============================================
//==================================================RX===============================================
//==================================================RX===============================================
wire             S_RX_D11              ;
wire             S_RX_D10              ;
wire             S_RX_D9               ;
wire             S_RX_D8               ;
wire             S_RX_D7               ;
wire             S_RX_D6               ;
wire             S_RX_D5               ;
wire             S_RX_D4               ;
wire             S_RX_D3               ;
wire             S_RX_D2               ;
wire             S_RX_D1               ;
wire             S_RX_D0               ;
wire             S_RX_FRAME            ;
wire             S_DATA_CLK            ;
wire             S_DATA_CLK_IDELAY_OUT ;
`ifdef ANLOGIC_DR1

// DYNAMIC_IDELAY 必须直连 pin，然后再上 BUFG
// 固件通过 reg 0x2C 写入 S_CNTVALUEIN1[4:0] 控制延时 tap (0~31)
DR1_LOGIC_DYNAMIC_IDELAY U_DATA_CLK_IDELAY (
    .i        (I_DATA_CLK_P         ),
    .indly_en (1'b1                  ),
    .in_dly   (S_CNTVALUEIN1        ),
    .o        (S_DATA_CLK_IDELAY_OUT)
);

DR1_LOGIC_BUFG DR1_LOGIC_BUFG_RX_CLK(
    .o(S_DATA_CLK),
    .i(S_DATA_CLK_IDELAY_OUT)
);
assign S_RX_FRAME = I_RX_FRAME_P;

// P1 port (I_RX_D): 双向，RX时 p1_dir_sel=1(高阻输入)，TX时 p1_dir_sel=0(输出驱动)
DR1_LOGIC_IOTRIBUF IOTRIBUF_RX5 (.o(S_RX_D11), .io(I_RX_D5_P), .i(S_TX_PDATA12[11]), .t(p1_dir_sel));
DR1_LOGIC_IOTRIBUF IOTRIBUF_RX4 (.o(S_RX_D10), .io(I_RX_D4_P), .i(S_TX_PDATA12[10]), .t(p1_dir_sel));
DR1_LOGIC_IOTRIBUF IOTRIBUF_RX3 (.o(S_RX_D9 ), .io(I_RX_D3_P), .i(S_TX_PDATA12[9 ]), .t(p1_dir_sel));
DR1_LOGIC_IOTRIBUF IOTRIBUF_RX2 (.o(S_RX_D8 ), .io(I_RX_D2_P), .i(S_TX_PDATA12[8 ]), .t(p1_dir_sel));
DR1_LOGIC_IOTRIBUF IOTRIBUF_RX1 (.o(S_RX_D7 ), .io(I_RX_D1_P), .i(S_TX_PDATA12[7 ]), .t(p1_dir_sel));
DR1_LOGIC_IOTRIBUF IOTRIBUF_RX0 (.o(S_RX_D6 ), .io(I_RX_D0_P), .i(S_TX_PDATA12[6 ]), .t(p1_dir_sel));

// P0 port (O_TX_D): 双向，TX时 p0_dir_sel=0(输出驱动)，RX时 p0_dir_sel=1(高阻输入)
DR1_LOGIC_IOTRIBUF IOTRIBUF_TX5 (.o(S_RX_D5), .io(O_TX_D5_P), .i(S_TX_PDATA12[5]), .t(p0_dir_sel));
DR1_LOGIC_IOTRIBUF IOTRIBUF_TX4 (.o(S_RX_D4), .io(O_TX_D4_P), .i(S_TX_PDATA12[4]), .t(p0_dir_sel));
DR1_LOGIC_IOTRIBUF IOTRIBUF_TX3 (.o(S_RX_D3), .io(O_TX_D3_P), .i(S_TX_PDATA12[3]), .t(p0_dir_sel));
DR1_LOGIC_IOTRIBUF IOTRIBUF_TX2 (.o(S_RX_D2), .io(O_TX_D2_P), .i(S_TX_PDATA12[2]), .t(p0_dir_sel));
DR1_LOGIC_IOTRIBUF IOTRIBUF_TX1 (.o(S_RX_D1), .io(O_TX_D1_P), .i(S_TX_PDATA12[1]), .t(p0_dir_sel));
DR1_LOGIC_IOTRIBUF IOTRIBUF_TX0 (.o(S_RX_D0), .io(O_TX_D0_P), .i(S_TX_PDATA12[0]), .t(p0_dir_sel));

`else
    IBUFGDS IBUFDS_RX_CLK(   
        .O(S_DATA_CLK   ),
        .I(I_DATA_CLK_P ),
        .IB(I_DATA_CLK_N)
    );

    IBUFDS IBUFDS_RX_FRAME(   
        .O(S_RX_FRAME   ),
        .I(I_RX_FRAME_P ),
        .IB(I_RX_FRAME_N)
    );

   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_RX5 (
      .O(S_RX_D11),     // Buffer output
      .IO(I_RX_D5_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(I_RX_D5_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[11]),     // Buffer input
      .T(p1_dir_sel)      // 3-state enable input, high=input, low=output
   );

   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_RX4(
      .O(S_RX_D10),     // Buffer output
      .IO(I_RX_D4_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(I_RX_D4_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[10]),     // Buffer input
      .T(p1_dir_sel)      // 3-state enable input, high=input, low=output
   );

   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_RX3 (
      .O(S_RX_D9),     // Buffer output
      .IO(I_RX_D3_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(I_RX_D3_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[9]),     // Buffer input
      .T(p1_dir_sel)      // 3-state enable input, high=input, low=output
   );

   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_RX2 (
      .O(S_RX_D8),     // Buffer output
      .IO(I_RX_D2_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(I_RX_D2_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[8]),     // Buffer input
      .T(p1_dir_sel)      // 3-state enable input, high=input, low=output
   );

   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_RX1 (
      .O(S_RX_D7),     // Buffer output
      .IO(I_RX_D1_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(I_RX_D1_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[7]),     // Buffer input
      .T(p1_dir_sel)      // 3-state enable input, high=input, low=output
   );

   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_RX0 (
      .O(S_RX_D6),     // Buffer output
      .IO(I_RX_D0_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(I_RX_D0_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[6]),     // Buffer input
      .T(p1_dir_sel)      // 3-state enable input, high=input, low=output
   );
 
   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_TX5 (
      .O(S_RX_D5),     // Buffer output
      .IO(O_TX_D5_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(O_TX_D5_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[5]),     // Buffer input
      .T(p0_dir_sel)      // 3-state enable input, high=input, low=output
   );

   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_TX4 (
      .O(S_RX_D4),     // Buffer output
      .IO(O_TX_D4_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(O_TX_D4_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[4]),     // Buffer input
      .T(p0_dir_sel)      // 3-state enable input, high=input, low=output
   );

   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_TX3 (
      .O(S_RX_D3),     // Buffer output
      .IO(O_TX_D3_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(O_TX_D3_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[3]),     // Buffer input
      .T(p0_dir_sel)      // 3-state enable input, high=input, low=output
   );

   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_TX2 (
      .O(S_RX_D2),     // Buffer output
      .IO(O_TX_D2_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(O_TX_D2_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[2]),     // Buffer input
      .T(p0_dir_sel)      // 3-state enable input, high=input, low=output
   );

   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_TX1 (
      .O(S_RX_D1),     // Buffer output
      .IO(O_TX_D1_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(O_TX_D1_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[1]),     // Buffer input
      .T(p0_dir_sel)      // 3-state enable input, high=input, low=output
   );

   IOBUFDS #(
      .DIFF_TERM("TRUE"),     // Differential Termination ("TRUE"/"FALSE")
      .IBUF_LOW_PWR("TRUE"),   // Low Power - "TRUE", High Performance = "FALSE" 
      .IOSTANDARD("default"), // Specify the I/O standard
      .SLEW("SLOW")            // Specify the output slew rate
   ) IOBUFDS_TX0 (
      .O(S_RX_D0),     // Buffer output
      .IO(O_TX_D0_P),   // Diff_p inout (connect directly to top-level port)
      .IOB(O_TX_D0_N), // Diff_n inout (connect directly to top-level port)
      .I(S_TX_PDATA12[0]),     // Buffer input
      .T(p0_dir_sel)      // 3-state enable input, high=input, low=output
   );
`endif
assign  S_RX_PDATA12  = {S_RX_D11,S_RX_D10,S_RX_D9,S_RX_D8,S_RX_D7,S_RX_D6,S_RX_D5,S_RX_D4,S_RX_D3,S_RX_D2,S_RX_D1,S_RX_D0};
assign  S_RX_PFRAME   = S_RX_FRAME;
assign  S_RX_PCLK     = S_DATA_CLK;

//==================================================TX===============================================
//==================================================TX===============================================
//==================================================TX===============================================
`ifdef ANLOGIC_DR1
`else
OBUFDS OBUFDS_TX_FRAME(
    .O(O_TX_FRAME_P         ),
    .OB(O_TX_FRAME_N        ),
    .I (S_TX_PFRAME         )
);
OBUFDS OBUFDS_TX_CLK(
    .O(O_FB_CLK_P           ),
    .OB(O_FB_CLK_N          ),
    .I (S_FB_CLK            )         
);
`endif
end
else// if(CMOS_LVDS == 4)
begin : CMOS_BC
assign   S_RX_PDATA12  = {I_RX_D5_P,I_RX_D5_N,I_RX_D4_P,I_RX_D4_N,I_RX_D3_P,I_RX_D3_N,I_RX_D2_P,I_RX_D2_N,I_RX_D1_P,I_RX_D1_N,I_RX_D0_P,I_RX_D0_N};
assign   S_RX_PFRAME   = I_RX_FRAME_P;
assign   S_RX_PCLK     = I_DATA_CLK_P;

//==================================================TX===============================================
//==================================================TX===============================================
//==================================================TX===============================================
assign   I_RX_D5_P     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[11] : 1'bz;
assign   I_RX_D5_N     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[10] : 1'bz;
assign   I_RX_D4_P     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[9 ] : 1'bz;
assign   I_RX_D4_N     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[8 ] : 1'bz;
assign   I_RX_D3_P     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[7 ] : 1'bz;
assign   I_RX_D3_N     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[6 ] : 1'bz;
assign   I_RX_D2_P     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[5 ] : 1'bz;
assign   I_RX_D2_N     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[4 ] : 1'bz;
assign   I_RX_D1_P     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[3 ] : 1'bz;
assign   I_RX_D1_N     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[2 ] : 1'bz;
assign   I_RX_D0_P     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[1 ] : 1'bz;
assign   I_RX_D0_N     = (S_BBP_MODEBC  & O_TXNRX) ? S_TX_PDATA12[0 ] : 1'bz;

assign   O_TX_FRAME_P  = S_TX_PFRAME     ; 
assign   O_TX_FRAME_N  = 1'b0            ;
assign   O_FB_CLK_P    = S_FB_CLK        ;  
assign   O_FB_CLK_N    = 1'b0            ;

end
endgenerate



`ifdef ANLOGIC_DR1
    // DR1: IDELAY 已在 BUFG 前面，此处直连
    assign S_DATA_CLK_D   = S_RX_PCLK;
    assign S_CNTVALUEOUT1 = S_CNTVALUEIN1;
`else
    IDELAYCTRL IDELAYCTRL_U (
        .RDY    ( ),
        .REFCLK (S_DLY_CLK),
        .RST    (~I_reset_n)
    );

    IDELAYE2 #(
        .CINVCTRL_SEL("FALSE"),
        .DELAY_SRC("IDATAIN"),
        .HIGH_PERFORMANCE_MODE("TRUE"),
        .IDELAY_TYPE("VAR_LOAD"),
        .IDELAY_VALUE(0),
        .PIPE_SEL("FALSE"),
        .REFCLK_FREQUENCY(200.0),
        .SIGNAL_PATTERN("CLOCK")
    ) IDELAYE2_CLK (
        .CNTVALUEOUT (S_CNTVALUEOUT1),
        .DATAOUT     (S_DATA_CLK_D),
        .C           (S_DLY_CLK),
        .CE          (1'b0),
        .CINVCTRL    (1'b0),
        .CNTVALUEIN  (S_CNTVALUEIN1),
        .DATAIN      (1'b0),
        .IDATAIN     (S_RX_PCLK),
        .INC         (1'b0),
        .LD          (1'b1),
        .LDPIPEEN    (1'b0),
        .REGRST      (~I_reset_n)
    );
`endif

//======================================TX_SHARE_PATH=====================================
//======================================TX_SHARE_PATH=====================================
//======================================TX_SHARE_PATH=====================================
`ifdef ANLOGIC_DR1
    PLLF9F0D0P0_0 SYS_CLK_U(
          .refclk                   (I_BOARD_CLK),
          .clk0_out                 (O_SYS_CLK),
          .clk1_out                 (S_FIR_CLK),
          .clk2_out                 (S_DLY_CLK),
          .lock                     (S_sys_clk_lock)
        
        
    );


   DR1_LOGIC_BUFG BUFG_inst (
      .o(S_DATA_CLK_D0), // 1-bit output: Clock output
      .i(S_DATA_CLK_D)  // 1-bit input: Clock input
      );
`else


SYS_CLK SYS_CLK_U(
    .clk_out1                      (O_SYS_CLK                                ),  //250M     
    .clk_out2                      (S_FIR_CLK                                ),  //200M    
    .clk_out3                      (S_DLY_CLK                                ),  //200M    
    .reset                         (1'b0                                     ),  
    .locked                        (S_sys_clk_lock                           ),        
    .clk_in1                       (I_BOARD_CLK                              )   //200M
    );          
	
   BUFG BUFG_inst (
      .O(S_DATA_CLK_D0), // 1-bit output: Clock output
      .I(S_DATA_CLK_D)  // 1-bit input: Clock input
   );
   
`endif
/*	
CLOCK_Phase CLOCK_Phase_U (
    .clk_out1                      (S_DATA_CLK_D0                            ),   //250M    0 
    .clk_out2                      (S_QEC_CLK                                ),   //125M    90  
    .clk_out3                      (S_DATA_CLK_D1                            ),   //62M5    90 
    .reset                         (1'b0                                     ),            
    .locked                        (S_data_clk_lock                          ),        
    .clk_in1                       (S_DATA_CLK_D                             )    //250M
    );   
*/
assign  S_data_clk_lock = 1'b1 ;
    
reg    [19:0]    S_1ms_cnt              ;
reg              S_1ms_en               ;
reg    [31:0]    S_data_clk_cnt         ;
reg    [31:0]    S_dataclk_1ms_cnt      ;
reg    [31:0]    S_sysclk_1ms_cnt_dff1  ;
reg    [31:0]    S_sysclk_1ms_cnt_dff2  ;
reg    [31:0]    S_sysclk_1ms_cnt_dff3  ;
reg    [31:0]    S_sysclk_1ms_cnt       ;

always@(posedge S_DLY_CLK or negedge S_RESETB_FP)
begin
    if(!S_RESETB_FP)
    begin
        S_1ms_cnt    <= 20'd0; 
    end
    else if(S_1ms_en)
    begin
        S_1ms_cnt    <= 20'd0;   
    end
    else
    begin
        S_1ms_cnt    <= S_1ms_cnt + 'b1  ; 
    end
end

always@(posedge S_DLY_CLK or negedge S_RESETB_FP)
begin
    if(!S_RESETB_FP)
    begin
        S_1ms_en    <= 1'b0; 
    end
    else if(S_1ms_cnt == 20'd199998)
    begin
        S_1ms_en    <= 1'b1;       
    end
    else
    begin
        S_1ms_en    <= 1'b0;   
    end
end

`ifdef ANLOGIC_DR1
    cdc_pulse_toggle #(
        .DEST_SYNC_FF(2)
    ) u_cdc_pulse (
        .src_clk   (S_DLY_CLK),
        .src_rst   (~S_RESETB_FP),
        .src_pulse (S_1ms_en),
    
        .dest_clk  (S_DATA_CLK_D0),
        .dest_rst  (~S_data_clk_lock),
        .dest_pulse(S_dataclk_1ms_en)
    );
    
`else

   xpm_cdc_pulse #(
      .DEST_SYNC_FF(2),   // DECIMAL; range: 2-10
      .INIT_SYNC_FF(0),   // DECIMAL; 0=disable simulation init values, 1=enable simulation init values
      .REG_OUTPUT(0),     // DECIMAL; 0=disable registered output, 1=enable registered output
      .RST_USED(1),       // DECIMAL; 0=no reset, 1=implement reset
      .SIM_ASSERT_CHK(0)  // DECIMAL; 0=disable simulation messages, 1=enable simulation messages
   )
   xpm_cdc_pulse_inst (
      .dest_pulse(S_dataclk_1ms_en), // 1-bit output: Outputs a pulse the size of one dest_clk period when a pulse
                               // transfer is correctly initiated on src_pulse input. This output is
                               // combinatorial unless REG_OUTPUT is set to 1.

      .dest_clk(S_DATA_CLK_D0),     // 1-bit input: Destination clock.
      .dest_rst(~S_data_clk_lock),     // 1-bit input: optional; required when RST_USED = 1
      .src_clk(S_DLY_CLK),       // 1-bit input: Source clock.
      .src_pulse(S_1ms_en),   // 1-bit input: Rising edge of this signal initiates a pulse transfer to the
                               // destination clock domain. The minimum gap between each pulse transfer must be
                               // at the minimum 2*(larger(src_clk period, dest_clk period)). This is measured
                               // between the falling edge of a src_pulse to the rising edge of the next
                               // src_pulse. This minimum gap will guarantee that each rising edge of src_pulse
                               // will generate a pulse the size of one dest_clk period in the destination
                               // clock domain. When RST_USED = 1, pulse transfers will not be guaranteed while
                               // src_rst and/or dest_rst are asserted.

      .src_rst(~S_RESETB_FP)        // 1-bit input: optional; required when RST_USED = 1
   );
`endif


always@(posedge S_DATA_CLK_D0 or negedge S_data_clk_lock)
begin
    if(!S_data_clk_lock)
    begin
        S_data_clk_cnt    <= 32'd0; 
    end
    else if(S_dataclk_1ms_en)
    begin
        S_data_clk_cnt    <= 32'd0;   
    end
    else
    begin
        S_data_clk_cnt    <= S_data_clk_cnt + 'b1  ; 
    end
end

always@(posedge S_DATA_CLK_D0 or negedge S_data_clk_lock)
begin
    if(!S_data_clk_lock)
    begin
        S_dataclk_1ms_cnt    <= 32'd0; 
    end
    else if(S_dataclk_1ms_en)
    begin
        S_dataclk_1ms_cnt    <= S_data_clk_cnt;   
    end
    else
    begin
        S_dataclk_1ms_cnt    <= S_dataclk_1ms_cnt ; 
    end
end

always@(posedge O_SYS_CLK)
begin
    S_sysclk_1ms_cnt_dff1    <= S_dataclk_1ms_cnt;   
    S_sysclk_1ms_cnt_dff2    <= S_sysclk_1ms_cnt_dff1;   
    S_sysclk_1ms_cnt_dff3    <= S_sysclk_1ms_cnt_dff2;   
end

always@(posedge O_SYS_CLK)
begin
    if(S_sysclk_1ms_cnt_dff2 == S_sysclk_1ms_cnt_dff3) begin
        S_sysclk_1ms_cnt    <= S_sysclk_1ms_cnt_dff2 ;
    end
end
FPGA_Reg 
    #
    (
        .CMOS_LVDS                 (CMOS_LVDS                                )
    )
    FPGA_Reg_U(
    .I_reset_n                     (I_reset_n                                ),
    .I_sys_clk                     (O_SYS_CLK                                ),  

    .I_M_AVALON_address            (I_M_AVALON_address                       ),
    .I_M_AVALON_byteenable         (I_M_AVALON_byteenable                    ),
    .I_M_AVALON_read               (I_M_AVALON_read                          ),
    .O_M_AVALON_readdata           (O_M_AVALON_readdata                      ),
    .O_M_AVALON_readdatavalid      (O_M_AVALON_readdatavalid                 ),
    .O_M_AVALON_response           (O_M_AVALON_response                      ),
    .O_M_AVALON_waitrequest        (O_M_AVALON_waitrequest                   ),
    .I_M_AVALON_write              (I_M_AVALON_write                         ),
    .I_M_AVALON_writedata          (I_M_AVALON_writedata                     ),
    .O_M_AVALON_writeresponsevalid (O_M_AVALON_writeresponsevalid            ),

    //.O_AXI_S0_address              (S_AXI_S0_address                         ),
    //.O_AXI_S0_burstcount           (S_AXI_S0_burstcount                      ),
    //.O_AXI_S0_read                 (S_AXI_S0_read                            ),
    //.I_AXI_S0_readdata             (S_AXI_S0_readdata                        ),
    //.I_AXI_S0_readdatavalid        (S_AXI_S0_readdatavalid                   ),
    //.O_AXI_S0_write                (S_AXI_S0_write                           ),
    //.O_AXI_S0_writedata            (S_AXI_S0_writedata                       ),

    .O_HP0_Address_Base            (S_HP0_Address_Base                       ),
    .O_HP0_Address_Base1           (S_HP0_Address_Base1                      ),
    .O_HP0_BURST_LEN               (S_HP0_BURST_LEN                          ),
    .O_HP0_WR_LEN                  (S_HP0_WR_LEN                             ),
    .O_HP0_WR_LEN1                 (S_HP0_WR_LEN1                            ),

    .O_MM_wr_pulse                 (S_MM_wr_pulse                            ),
    .O_MM_rd_pulse                 (S_MM_rd_pulse                            ),
    .O_MM_address                  (S_MM_address                             ),
    .O_MM_write_data               (S_MM_write_data                          ),
    .I_MM_read_data1               (S_MM_read_data1                          ),
    .I_MM_read_data2               (S_MM_read_data2                          ),
    .I_MM_read_data3               (S_MM_read_data3                          ),

    .O_RESETB_AD                   (O_RESETB                                 ),
    .O_RESETB_FPGA                 (S_RESETB_FP                              ),
    .O_RESETB_QEC                  (S_RESETB_QEC                             ),
    .O_RESETB_TRACK                (S_RESETB_TRACK                           ),
    .O_AD_PIN_CTRL                 (S_AD_PIN_CTRL                            ),
    .I_CTRL_OUT                    ({I_CTRL_OUT7,I_CTRL_OUT6,I_CTRL_OUT5,I_CTRL_OUT4,I_CTRL_OUT3,I_CTRL_OUT2,I_CTRL_OUT1,I_CTRL_OUT0}),

    .O_burst_rx_control            (S_burst_rx_control                       ),
    .O_prbs_start                  (S_prbs_start                             ),
    .I_prbs_error1                 (S_data_clk_lock),//S_prbs_error1         ),
    .I_prbs_error_counter1         (S_prbs_error_counter1                    ),
    .I_prbs_error2                 (S_sys_clk_lock),//S_prbs_error2          ),
    .I_ch0_check_status            (S_ch0_check_status                       ),
    .I_ch0_matched_counter         (S_ch0_matched_counter                    ),
    .I_ch1_check_status            (S_ch1_check_status                       ),
    .I_ch1_matched_counter         (S_ch1_matched_counter                    ),
    .I_prbs_error3                 (1'b0                                     ),
    .I_prbs_error_counter3         (S_prbs_error_counter3                    ),

    .I_dataclk_1ms_cnt             (S_sysclk_1ms_cnt                         ),
    .I_fifo64_overflow             (S_fifo64_overflow                        ),
    .I_rd_data_count               (S_rd_data_count                          ),
    .I_wr_data_count               (S_wr_data_count                          ),
    .I_fifo64_data_rx_count        (S_fifo64_data_rx_count                   ),
    .I_fifo64_data_tx_count        (S_fifo64_data_tx_count                   ),
    .O_adc_control                 (S_adc_control                            ),
    
    .O_chip0_RX1_DATA_SEL                  (S_chip0_RX1_DATA_SEL                     ),
    .O_chip0_RX2_DATA_SEL                  (S_chip0_RX2_DATA_SEL                     ),
    .O_reg_fft_cnt                 (S_reg_fft_cnt                              ),    
	.I_A_ch0_ch1_phase_diff        (S_A_ch0_ch1_phase_diff),
    .O_lvds_cap_rst_n              (S_lvds_cap_rst_n                         ),
    .O_lvds_cap_en                 (S_lvds_cap_en                            ),
    .O_lvds_cap_clr                (S_lvds_cap_clr                           ),
    .O_lvds_cap_rd_addr            (S_lvds_cap_rd_addr                       ),
    .I_lvds_cap_status             (S_lvds_cap_status                        ),
    .I_lvds_cap_data               (S_lvds_cap_data                          ),
    
    .O_dac_control                 (S_dac_control                            ),
    .O_rx_fir_bypsss               (S_rx_fir_bypsss                          ),
    .O_CLK_EDGE_SEL                (S_CLK_EDGE_SEL                           ),
    .O_dac_source                  (S_dac_source                             ),
    .O_BBP_MODE                    (S_BBP_MODE                               ),
    .O_adc_chan_sel                (S_adc_chan_sel                           ),
    .O_dac_chan_sel                (S_dac_chan_sel                           ),
    .O_adc_fifo_reset              (S_adc_fifo_reset                         ),
    .O_rxdata2txbuff_en            (S_rxdata2txbuff_en                       ),
    .O_trig_restart                (S_trig_restart                           ),
    //.O_tx_bram_throd               (S_tx_bram_throd                          ),
    .O_tx_fir_bypsss               (S_tx_fir_bypsss                          ),
    .O_txfir_sel                   (S_txfir_sel                              ),

    .O_FB_CLK_EN                   (S_FB_CLK_EN                              ),
    .O_TX_FRAME_EN                 (S_TX_FRAME_EN                            ),
    .O_prbs_seq_Q_key              (S_prbs_seq_Q_key                         ),    
    
    .O_clk_sel            (S_clk_sel    ),//output      
    //.O_wait_to_alert                      (S_wait_to_alert                         ),
    //.O_ch0_cfg_dc_tracking_ena            (S_ch0_cfg_dc_tracking_ena    ),//output      
    //.O_ch0_cfg_acc_num                    (S_ch0_cfg_acc_num            ),//output      [ 1: 0]
    //.O_ch0_cfg_fast_settle_num            (S_ch0_cfg_fast_settle_num    ),//output      [ 7: 0]
    //.O_ch0_cfg_fast_settle_coeff          (S_ch0_cfg_fast_settle_coeff  ),//output      [ 3: 0]
    //.O_ch0_cfg_slow_settle_coeff          (S_ch0_cfg_slow_settle_coeff  ),//output      [ 3: 0]
    //.O_ch0_cfg_read_dc_result             (S_ch0_cfg_read_dc_result     ),//output      
    //.I_ch0_rpt_dc_result_i                (S_ch0_rpt_dc_result_i        ),//input       [13: 0]
    //.I_ch0_rpt_dc_result_q                (S_ch0_rpt_dc_result_q        ),//input       [13: 0]
    //.I_ch0_rpt_dc_tracking_state          (S_ch0_rpt_dc_tracking_state  ),//input       
    //.O_ch0_cfg_slow_settle_num            (S_ch0_cfg_slow_settle_num    ),//output      [ 7: 0]
    //.O_ch0_dc_fast_slow_restart_en        (S_ch0_dc_fast_slow_restart_en),//output             
    //.O_ch0_dc_i_th                        (S_ch0_dc_i_th                ),//output      [15: 0]
    //.O_ch0_dc_q_th                        (S_ch0_dc_q_th                ),//output      [15: 0]
    //.O_ch0_vio_cnt_th                     (S_ch0_vio_cnt_th             ),//output      [ 7: 0]
    //.I_ch0_vio_cnt_rpt                    (S_ch0_vio_cnt_rpt            ),//input       [ 7: 0]
    //
    //.O_ch1_cfg_dc_tracking_ena            (S_ch1_cfg_dc_tracking_ena    ),//output      
    //.O_ch1_cfg_acc_num                    (S_ch1_cfg_acc_num            ),//output      [ 1: 0]
    //.O_ch1_cfg_fast_settle_num            (S_ch1_cfg_fast_settle_num    ),//output      [ 7: 0]
    //.O_ch1_cfg_fast_settle_coeff          (S_ch1_cfg_fast_settle_coeff  ),//output      [ 3: 0]
    //.O_ch1_cfg_slow_settle_coeff          (S_ch1_cfg_slow_settle_coeff  ),//output      [ 3: 0]
    //.O_ch1_cfg_read_dc_result             (S_ch1_cfg_read_dc_result     ),//output      
    //.I_ch1_rpt_dc_result_i                (S_ch1_rpt_dc_result_i        ),//input       [13: 0]
    //.I_ch1_rpt_dc_result_q                (S_ch1_rpt_dc_result_q        ),//input       [13: 0]
    //.I_ch1_rpt_dc_tracking_state          (S_ch1_rpt_dc_tracking_state  ),//input       
    //.O_ch1_cfg_slow_settle_num            (S_ch1_cfg_slow_settle_num    ),//output      [ 7: 0]
    //.O_ch1_dc_fast_slow_restart_en        (S_ch1_dc_fast_slow_restart_en),//output             
    //.O_ch1_dc_i_th                        (S_ch1_dc_i_th                ),//output      [15: 0]
    //.O_ch1_dc_q_th                        (S_ch1_dc_q_th                ),//output      [15: 0]
    //.O_ch1_vio_cnt_th                     (S_ch1_vio_cnt_th             ),//output      [ 7: 0]
    //.I_ch1_vio_cnt_rpt                    (S_ch1_vio_cnt_rpt            ),//input       [ 7: 0]
    //
    //.O_start_p                              (S_start_p              ),
    //.O_phase_det_len                        (S_phase_det_len        ),
    //.O_cos_k                                (S_cos_k   ),
    //.O_sin_k                                (S_sin_k   ),
    //.I_phase_det_finish                     (S_phase_det_finish_QEC_CLK     ),
    //.I_ch0_res_i                            (S_ch0_res_i            ),
    //.I_ch0_res_q                            (S_ch0_res_q            ),
    //.I_ch1_res_i                            (S_ch1_res_i            ),
    //.I_ch1_res_q                            (S_ch1_res_q            ),
    //    
    //.O_ch0_cfg_qec_est_ena                (S_ch0_cfg_qec_est_ena            ),
    //.O_ch0_cfg_qec_est_tdd_delay          (S_ch0_cfg_qec_est_tdd_delay      ),
    //.O_ch0_cfg_qec_est_accu_num           (S_ch0_cfg_qec_est_accu_num       ),
    //.O_ch0_cfg_qec_est_dc_mode            (S_ch0_cfg_qec_est_dc_mode        ),
    //.O_ch0_cfg_qec_est_dc_len             (S_ch0_cfg_qec_est_dc_len         ),
    //.O_ch0_cfg_qec_est_gain_delay_mode    (S_ch0_cfg_qec_est_gain_delay_mode), 
    //.O_ch0_cfg_qec_est_gain_delay_len     (S_ch0_cfg_qec_est_gain_delay_len ),
    //.O_ch0_cfg_qec_info_select            (S_ch0_cfg_qec_info_select        ),
    //.I_ch0_rpt_qec_flg_est_valid          (S_ch0_rpt_qec_flg_est_valid      ),
    //.I_ch0_rpt_qec_flg_gain_chg           (S_ch0_rpt_qec_flg_gain_chg       ),
    //.I_ch0_rpt_qec_flg_tdd                (S_ch0_rpt_qec_flg_tdd            ),
    //.I_ch0_rpt_qec_mag_ratio              (S_ch0_rpt_qec_mag_ratio          ),
    //.I_ch0_rpt_qec_ph_error               (S_ch0_rpt_qec_ph_error           ),
    //.I_ch0_rpt_qec_dc_remain_i            (S_ch0_rpt_qec_dc_remain_i        ),
    //.I_ch0_rpt_qec_dc_remain_q            (S_ch0_rpt_qec_dc_remain_q        ),
    //.I_ch0_rpt_qec_info                   (S_ch0_rpt_qec_info               ),
    //.I_ch0_rpt_qec_power_num              (S_ch0_rpt_qec_power_num          ),
    //
    //.O_ch1_cfg_qec_est_ena                (S_ch1_cfg_qec_est_ena            ),
    //.O_ch1_cfg_qec_est_tdd_delay          (S_ch1_cfg_qec_est_tdd_delay      ),
    //.O_ch1_cfg_qec_est_accu_num           (S_ch1_cfg_qec_est_accu_num       ),
    //.O_ch1_cfg_qec_est_dc_mode            (S_ch1_cfg_qec_est_dc_mode        ),
    //.O_ch1_cfg_qec_est_dc_len             (S_ch1_cfg_qec_est_dc_len         ),
    //.O_ch1_cfg_qec_est_gain_delay_mode    (S_ch1_cfg_qec_est_gain_delay_mode), 
    //.O_ch1_cfg_qec_est_gain_delay_len     (S_ch1_cfg_qec_est_gain_delay_len ),
    //.O_ch1_cfg_qec_info_select            (S_ch1_cfg_qec_info_select        ),
    //.I_ch1_rpt_qec_flg_est_valid          (S_ch1_rpt_qec_flg_est_valid      ),
    //.I_ch1_rpt_qec_flg_gain_chg           (S_ch1_rpt_qec_flg_gain_chg       ),
    //.I_ch1_rpt_qec_flg_tdd                (S_ch1_rpt_qec_flg_tdd            ),
    //.I_ch1_rpt_qec_mag_ratio              (S_ch1_rpt_qec_mag_ratio          ),
    //.I_ch1_rpt_qec_ph_error               (S_ch1_rpt_qec_ph_error           ),
    //.I_ch1_rpt_qec_dc_remain_i            (S_ch1_rpt_qec_dc_remain_i        ),
    //.I_ch1_rpt_qec_dc_remain_q            (S_ch1_rpt_qec_dc_remain_q        ),
    //.I_ch1_rpt_qec_info                   (S_ch1_rpt_qec_info               ),
    //.I_ch1_rpt_qec_power_num              (S_ch1_rpt_qec_power_num          ),

    .O_TDD_Control                 (S_TDD_Control                            ),
    .O_period_counter              (S_period_counter                         ),
    .O_TXNRX_R_counter1            (S_TXNRX_R_counter1                       ),
    .O_TXNRX_R_counter2            (S_TXNRX_R_counter2                       ),
    .O_TXNRX_R_counter3            (S_TXNRX_R_counter3                       ),
    .O_TXNRX_R_counter4            (S_TXNRX_R_counter4                       ),
    .O_TXNRX_R_counter5            (S_TXNRX_R_counter5                       ),
    .O_TXNRX_R_counter6            (S_TXNRX_R_counter6                       ),
    .O_TXNRX_R_counter7            (S_TXNRX_R_counter7                       ),
    .O_TXNRX_R_counter8            (S_TXNRX_R_counter8                       ),
    .O_TXNRX_F_counter1            (S_TXNRX_F_counter1                       ),
    .O_TXNRX_F_counter2            (S_TXNRX_F_counter2                       ),
    .O_TXNRX_F_counter3            (S_TXNRX_F_counter3                       ),
    .O_TXNRX_F_counter4            (S_TXNRX_F_counter4                       ),
    .O_TXNRX_F_counter5            (S_TXNRX_F_counter5                       ),
    .O_TXNRX_F_counter6            (S_TXNRX_F_counter6                       ),
    .O_TXNRX_F_counter7            (S_TXNRX_F_counter7                       ),
    .O_TXNRX_F_counter8            (S_TXNRX_F_counter8                       ),

    .O_ENABLE_R_counter1           (S_ENABLE_R_counter1                      ),
    .O_ENABLE_R_counter2           (S_ENABLE_R_counter2                      ),
    .O_ENABLE_R_counter3           (S_ENABLE_R_counter3                      ),
    .O_ENABLE_R_counter4           (S_ENABLE_R_counter4                      ),
    .O_ENABLE_R_counter5           (S_ENABLE_R_counter5                      ),
    .O_ENABLE_R_counter6           (S_ENABLE_R_counter6                      ),
    .O_ENABLE_R_counter7           (S_ENABLE_R_counter7                      ),
    .O_ENABLE_R_counter8           (S_ENABLE_R_counter8                      ),
    .O_ENABLE_F_counter1           (S_ENABLE_F_counter1                      ),
    .O_ENABLE_F_counter2           (S_ENABLE_F_counter2                      ),
    .O_ENABLE_F_counter3           (S_ENABLE_F_counter3                      ),
    .O_ENABLE_F_counter4           (S_ENABLE_F_counter4                      ),
    .O_ENABLE_F_counter5           (S_ENABLE_F_counter5                      ),
    .O_ENABLE_F_counter6           (S_ENABLE_F_counter6                      ),
    .O_ENABLE_F_counter7           (S_ENABLE_F_counter7                      ),
    .O_ENABLE_F_counter8           (S_ENABLE_F_counter8                      ),

    .O_SPI_EN                      (S_F_SPI_EN                               ),
    .O_SPI_CLK                     (S_F_SPI_CLK                              ),
    .O_SPI_MOSI                    (S_F_SPI_MOSI                             ),
    .I_SPI_MISO                    (I_SPI_DO   ),
    .O_SPI_SEL                     (S_SPI_SEL                                ),
    .O_CNTVALUEIN1                 (S_CNTVALUEIN1                            ),
    .I_CNTVALUEOUT1                (S_CNTVALUEOUT1                           ), 
    .O_CNTVALUEIN2                 (S_CNTVALUEIN2                            ),
    .I_CNTVALUEOUT2                (S_CNTVALUEOUT2                           ),
    .I_burst_state                 (S_burst_state                            ),
    .I_TXNRX                       (O_TXNRX                                  ),
    .o_rx_to_wait                  (o_rx_to_wait                             ),
    .o_wait_to_rx                  (o_wait_to_rx                             ),
    .p0_dir                        (p0_dir                                   ),
    .p1_dir                        (p1_dir                                   ),
    .swap_port_sel                 (swap_port_sel                            )                     
    );

/*
LB2AXI4 LB2AXI4_U(
    .I_sys_clk                     (O_SYS_CLK                                ),
    .I_reset_n                     (S_RESETB_FP                              ),
    .I_sys_wr_pulse                (S_AXI_S0_write                           ),
    .I_sys_wr_address              (S_AXI_S0_address                         ),
    .I_sys_wr_data                 (S_AXI_S0_writedata                       ),
    .I_sys_wr_data_en              (S_AXI_S0_write                           ),
    .I_sys_wr_last                 (S_AXI_S0_write                           ),
    .I_sys_rd_pulse                (S_AXI_S0_read                            ),
    .I_sys_rd_address              (S_AXI_S0_address                         ),
    .O_sys_rd_data                 (S_AXI_S0_readdata                        ),
    .O_sys_rd_data_en              (S_AXI_S0_readdatavalid                   ),

    .I_burst_len                   (8'b0                                     ),

    .O_S00_AXI_araddr              (O_S01_AXI_araddr                         ),      
    .O_S00_AXI_arburst             (O_S01_AXI_arburst                        ),           
    .O_S00_AXI_arcache             (O_S01_AXI_arcache                        ),           
    .O_S00_AXI_arid                (O_S01_AXI_arid                           ),        
    .O_S00_AXI_arlen               (O_S01_AXI_arlen                          ),         
    .O_S00_AXI_arlock              (O_S01_AXI_arlock                         ),          
    .O_S00_AXI_arprot              (O_S01_AXI_arprot                         ),          
    .O_S00_AXI_arqos               (O_S01_AXI_arqos                          ),         
    .I_S00_AXI_arready             (I_S01_AXI_arready                        ),           
    .O_S00_AXI_arregion            (O_S01_AXI_arregion                       ),            
    .O_S00_AXI_arsize              (O_S01_AXI_arsize                         ),          
    .O_S00_AXI_aruser              (O_S01_AXI_aruser                         ),          
    .O_S00_AXI_arvalid             (O_S01_AXI_arvalid                        ),      
    .O_S00_AXI_awaddr              (O_S01_AXI_awaddr                         ),          
    .O_S00_AXI_awburst             (O_S01_AXI_awburst                        ),           
    .O_S00_AXI_awcache             (O_S01_AXI_awcache                        ),           
    .O_S00_AXI_awid                (O_S01_AXI_awid                           ),        
    .O_S00_AXI_awlen               (O_S01_AXI_awlen                          ),         
    .O_S00_AXI_awlock              (O_S01_AXI_awlock                         ),          
    .O_S00_AXI_awprot              (O_S01_AXI_awprot                         ),          
    .O_S00_AXI_awqos               (O_S01_AXI_awqos                          ),         
    .I_S00_AXI_awready             (I_S01_AXI_awready                        ),           
    .O_S00_AXI_awregion            (O_S01_AXI_awregion                       ),            
    .O_S00_AXI_awsize              (O_S01_AXI_awsize                         ),          
    .O_S00_AXI_awuser              (O_S01_AXI_awuser                         ),          
    .O_S00_AXI_awvalid             (O_S01_AXI_awvalid                        ),  
    .I_S00_AXI_bid                 (I_S01_AXI_bid                            ),       
    .O_S00_AXI_bready              (O_S01_AXI_bready                         ),          
    .I_S00_AXI_bresp               (I_S01_AXI_bresp                          ),         
    .I_S00_AXI_bvalid              (I_S01_AXI_bvalid                         ),     
    .I_S00_AXI_rdata               (I_S01_AXI_rdata                          ),         
    .I_S00_AXI_rid                 (I_S01_AXI_rid                            ),       
    .I_S00_AXI_rlast               (I_S01_AXI_rlast                          ),         
    .O_S00_AXI_rready              (O_S01_AXI_rready                         ),          
    .I_S00_AXI_rresp               (I_S01_AXI_rresp                          ),         
    .I_S00_AXI_ruser               (I_S01_AXI_ruser                          ),         
    .I_S00_AXI_rvalid              (I_S01_AXI_rvalid                         ), 
    .O_S00_AXI_wdata               (O_S01_AXI_wdata                          ),
    .O_S00_AXI_wid                 (O_S01_AXI_wid                            ),         
    .O_S00_AXI_wlast               (O_S01_AXI_wlast                          ),         
    .I_S00_AXI_wready              (I_S01_AXI_wready                         ),          
    .O_S00_AXI_wstrb               (O_S01_AXI_wstrb                          ),         
    .O_S00_AXI_wuser               (O_S01_AXI_wuser                          ),         
    .O_S00_AXI_wvalid              (O_S01_AXI_wvalid                         ),
    .O_write_done                  (                                         ),
    .O_read_done                   (                                         ),
    .O_bus_busy                    (                                         )  
    );
*/


reg    [63:0]    S_adc_test_data       ;
reg              S_adc_test_data_en    ;
always@(posedge O_SYS_CLK or negedge S_RESETB_FP)
begin
    if(!S_RESETB_FP)
    begin
        S_adc_test_data    <= 64'h00000000; 
        S_adc_test_data_en <= 1'b0;   
    end
    else if(S_fifo64_read_en)
    begin
        S_adc_test_data    <= S_adc_test_data + 64'h0000000100000001; 
        S_adc_test_data_en <= 1'b1;   
    end
    else
    begin
        S_adc_test_data    <= S_adc_test_data  ; 
        S_adc_test_data_en <= 1'b0;   
    end
end



Burst_Control1 Burst_Control_U(
    .I_sys_clk                     (O_SYS_CLK                                ),
    .I_reset_n                     (S_RESETB_FP                              ),
    .I_MM_wr_pulse                 (S_MM_wr_pulse                            ),
    .I_MM_rd_pulse                 (S_MM_rd_pulse                            ),
    .I_MM_address                  (S_MM_address                             ),
    .I_MM_write_data               (S_MM_write_data                          ),
    .O_MM_read_data                (),//S_MM_read_data1                      ),

    .I_burst_rx_control            (S_burst_rx_control                       ),
    .I_trig_restart                (S_trig_restart                           ),
    .I_HP0_Address_tx              (S_HP0_Address_Base                       ),
    .I_HP0_Address_rx              (S_HP0_Address_Base1                      ),
    .I_burst_len                   (S_HP0_BURST_LEN                          ),                 
    .I_wr_len_tx                   ({1'b0,S_HP0_WR_LEN[31:1]}                ),
    .I_wr_len_rx                   ({1'b0,S_HP0_WR_LEN1[31:1]}               ),

    .O_adc_read_en                 (S_fifo64_read_en                         ), 
    .I_adc_data                    (S_fifo64_read_data                       ), //For Implement
    .I_adc_data_en                 (S_fifo64_read_data_en                    ), //For Implement
    //.I_adc_data                  (S_adc_test_data                          ), //Only for Sim
    //.I_adc_data_en               (S_adc_test_data_en                       ), //Only for Sim

    .O_dac_data                    (S_dac_data3                              ),
    .O_dac_data_en                 (S_dac_data3_en                           ),

    .I_adc_unread_count            (S_fifo64_data_rx_count                   ), //For Implement
    .I_dac_unwrite_count           (S_fifo64_data_tx_count                   ), //For Implement
    //.I_adc_unread_count          (11'd800                                  ), //Only for Sim
    //.I_dac_unwrite_count         (11'd80                                   ), //Only for Sim

    .O_S00_AXI_araddr              (O_S00_AXI_araddr                         ),      
    .O_S00_AXI_arburst             (O_S00_AXI_arburst                        ),           
    .O_S00_AXI_arcache             (O_S00_AXI_arcache                        ),           
    .O_S00_AXI_arid                (O_S00_AXI_arid                           ),        
    .O_S00_AXI_arlen               (O_S00_AXI_arlen                          ),         
    .O_S00_AXI_arlock              (O_S00_AXI_arlock                         ),          
    .O_S00_AXI_arprot              (O_S00_AXI_arprot                         ),          
    .O_S00_AXI_arqos               (O_S00_AXI_arqos                          ),         
    .I_S00_AXI_arready             (I_S00_AXI_arready                        ),           
    .O_S00_AXI_arregion            (O_S00_AXI_arregion                       ),            
    .O_S00_AXI_arsize              (O_S00_AXI_arsize                         ),          
    .O_S00_AXI_aruser              (O_S00_AXI_aruser                         ),          
    .O_S00_AXI_arvalid             (O_S00_AXI_arvalid                        ),      
    .O_S00_AXI_awaddr              (O_S00_AXI_awaddr                         ),          
    .O_S00_AXI_awburst             (O_S00_AXI_awburst                        ),           
    .O_S00_AXI_awcache             (O_S00_AXI_awcache                        ),           
    .O_S00_AXI_awid                (O_S00_AXI_awid                           ),        
    .O_S00_AXI_awlen               (O_S00_AXI_awlen                          ),         
    .O_S00_AXI_awlock              (O_S00_AXI_awlock                         ),          
    .O_S00_AXI_awprot              (O_S00_AXI_awprot                         ),          
    .O_S00_AXI_awqos               (O_S00_AXI_awqos                          ),         
    .I_S00_AXI_awready             (I_S00_AXI_awready                        ),           
    .O_S00_AXI_awregion            (O_S00_AXI_awregion                       ),            
    .O_S00_AXI_awsize              (O_S00_AXI_awsize                         ),          
    .O_S00_AXI_awuser              (O_S00_AXI_awuser                         ),          
    .O_S00_AXI_awvalid             (O_S00_AXI_awvalid                        ),  
    .I_S00_AXI_bid                 (I_S00_AXI_bid                            ),       
    .O_S00_AXI_bready              (O_S00_AXI_bready                         ),          
    .I_S00_AXI_bresp               (I_S00_AXI_bresp                          ),         
    .I_S00_AXI_bvalid              (I_S00_AXI_bvalid                         ),     
    .I_S00_AXI_rdata               (I_S00_AXI_rdata                          ),         
    .I_S00_AXI_rid                 (I_S00_AXI_rid                            ),       
    .I_S00_AXI_rlast               (I_S00_AXI_rlast                          ),         
    .O_S00_AXI_rready              (O_S00_AXI_rready                         ),          
    .I_S00_AXI_rresp               (I_S00_AXI_rresp                          ),         
    .I_S00_AXI_ruser               (I_S00_AXI_ruser                          ),         
    .I_S00_AXI_rvalid              (I_S00_AXI_rvalid                         ), 
    .O_S00_AXI_wdata               (O_S00_AXI_wdata                          ),
    .O_S00_AXI_wid                 (O_S00_AXI_wid                            ),         
    .O_S00_AXI_wlast               (O_S00_AXI_wlast                          ),         
    .I_S00_AXI_wready              (I_S00_AXI_wready                         ),          
    .O_S00_AXI_wstrb               (O_S00_AXI_wstrb                          ),         
    .O_S00_AXI_wuser               (O_S00_AXI_wuser                          ),         
    .O_S00_AXI_wvalid              (O_S00_AXI_wvalid                         ),
    .O_current_state               (S_burst_state                            ) 
    );




generate
if(BOARD_706_702 == 1)
begin : BOARD_706
BRAM_Interface BRAM_Interface_U(
    .I_sys_clk                     (O_SYS_CLK                                ),  
    .I_sys_clk1                    (O_SYS_CLK                                ),  
    .I_reset_n                     (S_RESETB_FP                              ),

    .I_MM_wr_pulse                 (S_MM_wr_pulse                            ),
    .I_MM_rd_pulse                 (S_MM_rd_pulse                            ),
    .I_MM_address                  (S_MM_address                             ),
    .I_MM_write_data               (S_MM_write_data                          ),
    .O_MM_read_data1               (S_MM_read_data1                          ),
    .O_MM_read_data2               (S_MM_read_data2                          ), 

    .I_rxdata2txbuff_en            (S_rxdata2txbuff_en                       ),
    .I_trig_restart                (S_trig_restart[0]                        ),
    .I_tx_bram_throd               (S_HP0_WR_LEN                             ),//S_tx_bram_throd                          ),

    .I_adc_data_i                  (S_adc_data_i                             ),
    .I_adc_data_q                  (S_adc_data_q                             ),
    .I_adc_data_en                 (S_adc_data_en                            ),

    .I_data_out_i                  (S_data_out_i                             ),
    .I_data_out_q                  (S_data_out_q                             ),
    .I_data_out_en                 (S_data_out_i_en & S_data_out_q_en        ),

    .I_dac_ready                   (S_dac_ready                              ),
    .O_dac_data_i                  (S_dac_data1_i                            ),
    .O_dac_data_q                  (S_dac_data1_q                            ),
    .O_dac_data_en                 (S_dac_data1_en                           )
    );
end
endgenerate

ERAME_Interface ERAM_Interface_U(
    .I_sys_clk                     (O_SYS_CLK                                ),  
    .I_sys_clk1                    (O_SYS_CLK                                ),  
    .I_reset_n                     (S_RESETB_FP                              ),

    .I_MM_wr_pulse                 (S_MM_wr_pulse                            ),
    .I_MM_rd_pulse                 (S_MM_rd_pulse                            ),
    .I_MM_address                  (S_MM_address                             ),
    .I_MM_write_data               (S_MM_write_data                          ),
    .O_MM_read_data1               (S_MM_read_data1                          ),
    .O_MM_read_data2               (S_MM_read_data2                          ), 

    .I_rxdata2txbuff_en            (S_rxdata2txbuff_en                       ),
    .I_trig_restart                (S_trig_restart[0]                        ),
    .I_tx_bram_throd               (S_HP0_WR_LEN                             ),//S_tx_bram_throd                          ),

    .I_adc_data_i                  (S_adc_data_i                             ),
    .I_adc_data_q                  (S_adc_data_q                             ),
    .I_adc_data_en                 (S_adc_data_en                            ),

    .I_data_out_i                  (S_data_out_i                             ),
    .I_data_out_q                  (S_data_out_q                             ),
    .I_data_out_en                 (S_data_out_i_en & S_data_out_q_en        ),

    .I_dac_ready                   (S_dac_ready                              ),
    .O_dac_data_i                  (S_dac_data1_i                            ),
    .O_dac_data_q                  (S_dac_data1_q                            ),
    .O_dac_data_en                 (S_dac_data1_en                           )
    );




ADC_Interface #
   (
       .CMOS_LVDS                 (CMOS_LVDS                                )
   )
   ADC_Interface_U(
   .I_sys_clk                     (O_SYS_CLK                                ),
   //.I_bbp_clk                   (S_DATA_CLK_D0                            ),    //For Simulation
   .I_bbp_clk                     (S_DATA_CLK_D0                            ),    //For Implement
   .I_qec_clk                     (S_QEC_CLK_tmp                                ),
   .I_reset_n                     (S_RESETB_FP                              ),
   .I_fifo_reset                  (S_adc_fifo_reset                         ),

   .I_P0_DATA                     (S_RX_PDATA12                             ),
   .I_P0_DATA_1                   (S_RX_PDATA12_1                           ),
   .I_RX_FRAME                    (S_RX_PFRAME                              ),
   .I_BBP_MODE                    (S_BBP_MODE                               ),
   .I_adc_chan_sel                (S_adc_chan_sel                           ),
   .I_READ_EN                     (1'b1                                     ),
   .RX1_DATA_SEL                  (S_chip0_RX1_DATA_SEL                     ),
   .RX2_DATA_SEL                  (S_chip0_RX2_DATA_SEL                     ),
   .O_data_i                      (S_adc_data_i                             ),
   .O_data_q                      (S_adc_data_q                             ),
   .O_data_en                     (S_adc_data_en                            ),
   .O_data_ch0_ch1                (S_data_ch0_ch1                            ),

   .O_ch0_data_i                  (S_ch0_out_i                             ),
   .O_ch0_data_q                  (S_ch0_out_q                             ),
   .O_ch1_data_i                  (S_ch1_out_i                             ),
   .O_ch1_data_q                  (S_ch1_out_q                             ),
   .O_ch_data_en                  (S_ch_data_en                             ),
   .O_dbg_p0_data_i               (S_adc_dbg_p0_data_i                      ),
   .O_dbg_p0_data_q               (S_adc_dbg_p0_data_q                      ),

   .I_fifo64_read_en              (S_fifo64_read_en                         ),
   .O_fifo64_read_data            (S_fifo64_read_data                       ),
   .O_fifo64_read_data_en         (S_fifo64_read_data_en                    ),
   .O_fifo64_data_count           (S_fifo64_data_rx_count                   ),

   .O_qec_data_out_i              (S_rx_qec_data_out_i                      ),
   .O_qec_data_out_q              (S_rx_qec_data_out_q                      ),
   .I_qec_data_in_i               (S_rx_qec_data_in_i                       ),
   .I_qec_data_in_q               (S_rx_qec_data_in_q                       ),

   //.O_ch0_out_i                   (S_ch0_out_i                             ),
   //.O_ch0_out_q                   (S_ch0_out_q                             ),
   //.O_ch1_out_i                   (S_ch1_out_i                             ),
   //.O_ch1_out_q                   (S_ch1_out_q                             ),
   //.I_ch0_in_i                    (S_ch0_in_i                              ),
   //.I_ch0_in_q                    (S_ch0_in_q                              ),
   //.I_ch1_in_i                    (S_ch1_in_i                              ),
   //.I_ch1_in_q                    (S_ch1_in_q                              ),


   .I_adda_loopback               (2'b00),//(S_adc_control[1:0]                       ),
   .I_TDD_Control                 (S_TDD_Control                            ),
   .I_period_counter              (S_period_counter                         ),
   .I_TXNRX_R_counter1            (S_TXNRX_R_counter1                       ),
   .I_TXNRX_R_counter2            (S_TXNRX_R_counter2                       ),
   .I_TXNRX_R_counter3            (S_TXNRX_R_counter3                       ),
   .I_TXNRX_R_counter4            (S_TXNRX_R_counter4                       ),
   .I_TXNRX_R_counter5            (S_TXNRX_R_counter5                       ),
   .I_TXNRX_R_counter6            (S_TXNRX_R_counter6                       ),
   .I_TXNRX_R_counter7            (S_TXNRX_R_counter7                       ),
   .I_TXNRX_R_counter8            (S_TXNRX_R_counter8                       ),
   .I_TXNRX_F_counter1            (S_TXNRX_F_counter1                       ),
   .I_TXNRX_F_counter2            (S_TXNRX_F_counter2                       ),
   .I_TXNRX_F_counter3            (S_TXNRX_F_counter3                       ),
   .I_TXNRX_F_counter4            (S_TXNRX_F_counter4                       ),
   .I_TXNRX_F_counter5            (S_TXNRX_F_counter5                       ),
   .I_TXNRX_F_counter6            (S_TXNRX_F_counter6                       ),
   .I_TXNRX_F_counter7            (S_TXNRX_F_counter7                       ),
   .I_TXNRX_F_counter8            (S_TXNRX_F_counter8                       ),
   .I_ENABLE_R_counter1           (S_ENABLE_R_counter1                      ),
   .I_ENABLE_R_counter2           (S_ENABLE_R_counter2                      ),
   .I_ENABLE_R_counter3           (S_ENABLE_R_counter3                      ),
   .I_ENABLE_R_counter4           (S_ENABLE_R_counter4                      ),
   .I_ENABLE_R_counter5           (S_ENABLE_R_counter5                      ),
   .I_ENABLE_R_counter6           (S_ENABLE_R_counter6                      ),
   .I_ENABLE_R_counter7           (S_ENABLE_R_counter7                      ),
   .I_ENABLE_R_counter8           (S_ENABLE_R_counter8                      ),
   .I_ENABLE_F_counter1           (S_ENABLE_F_counter1                      ),
   .I_ENABLE_F_counter2           (S_ENABLE_F_counter2                      ),
   .I_ENABLE_F_counter3           (S_ENABLE_F_counter3                      ),
   .I_ENABLE_F_counter4           (S_ENABLE_F_counter4                      ),
   .I_ENABLE_F_counter5           (S_ENABLE_F_counter5                      ),
   .I_ENABLE_F_counter6           (S_ENABLE_F_counter6                      ),
   .I_ENABLE_F_counter7           (S_ENABLE_F_counter7                      ),
   .I_ENABLE_F_counter8           (S_ENABLE_F_counter8                      ),

   .O_ensm_pin_control            (S_ensm_pin_control_rx                    ),
   .I_ensm_pin_control            ({O_ENABLE,O_TXNRX}                       ),

   .O_rd_data_count               (S_rd_data_count                          ),
   .O_fifo64_overflow             (S_fifo64_overflow                        ),
   .I_prbs_start                  (S_prbs_start                             ),
   .O_ch0_check_status            (S_ch0_check_status                       ),
   .O_ch0_matched_counter         (S_ch0_matched_counter                    ),
   .O_ch1_check_status            (S_ch1_check_status                       ),
   .O_ch1_matched_counter         (S_ch1_matched_counter                    ),
   .O_prbs_error_counter3         (S_prbs_error_counter3                    ),
   .swap_port_sel                 (swap_port_sel                            )
   );

// ==================== LVDS RX Unpack Mode 9 ====================
wire [11:0] S_unpack_rx1_i;
wire [11:0] S_unpack_rx1_q;
wire        S_unpack_rx1_valid;
wire [11:0] S_unpack_rx2_i;
wire [11:0] S_unpack_rx2_q;
wire        S_unpack_rx2_valid;
wire [3:0]  S_unpack_frame_hist;
wire        S_unpack_frame_locked;

//lvds_rx_unpack_mode9 U_RX_UNPACK_MODE9 (
//    .I_data_clk     (S_DATA_CLK_D0           ),
//    .I_reset_n      (S_RESETB_FP             ),
//    .I_data         (S_RX_PDATA12            ),
//    .I_frame        (S_RX_PFRAME             ),
//    .O_rx1_i        (S_unpack_rx1_i          ),
//    .O_rx1_q        (S_unpack_rx1_q          ),
//    .O_rx1_valid    (S_unpack_rx1_valid      ),
//    .O_rx2_i        (S_unpack_rx2_i          ),
//    .O_rx2_q        (S_unpack_rx2_q          ),
//    .O_rx2_valid    (S_unpack_rx2_valid      ),
//    .O_frame_hist   (S_unpack_frame_hist     ),
//    .O_frame_locked (S_unpack_frame_locked   )
//);

// ==================== ChipWatcher_1: lvds_rx_unpack_mode9 debug ====================
//ChipWatcher_1 chipwatcher_1 (
//    .clk     (S_DATA_CLK_D0            ),
//    .probe0  (S_unpack_rx1_valid       ),  // [0:0]  RX1 valid
//    .probe1  (S_unpack_rx1_i           ),  // [11:0] RX1 I
//    .probe2  (S_unpack_rx2_valid       ),  // [0:0]  RX2 valid
//    .probe3  (S_unpack_rx1_q           ),  // [11:0] RX1 Q
//    .probe4  (S_unpack_rx2_i           ),  // [11:0] RX2 I
//    .probe5  (S_RX_PFRAME             ),  // [0:0]  input frame
//    .probe6  (S_unpack_rx2_q           ),  // [11:0] RX2 Q
//    .probe7  (S_RX_PDATA12            ),  // [11:0] input raw DDR data
//    .probe8  (S_unpack_frame_locked    ),  // [0:0]  frame locked
//    .probe9  (S_unpack_frame_hist      ),  // [3:0]  frame history
//    .probe10 (O_TXNRX                 )   // [0:0]  TDD direction
//);



/*
    phase_diff_calc  
    #(
        .CHIP_NUM     (1)    
    )
    U_PHASE_DIFF_CALC (
        .I_sys_clk                     (O_SYS_CLK                                ),
        .I_reset_n                     (S_adc_fifo_reset                              ),
        .I_reg_fft_cnt                 (S_reg_fft_cnt                              ),
        .I_ch0_data_i_A                  (S_ch0_out_i                             ),
        .I_ch0_data_q_A                  (S_ch0_out_q                             ),
        .I_ch1_data_i_A                  (S_ch1_out_i                             ),
        .I_ch1_data_q_A                  (S_ch1_out_q                             ),
        .I_ch_data_en_A                  (S_ch_data_en                             ),        
        
        .I_ch0_data_i_B                  (                             ),
        .I_ch0_data_q_B                  (                             ),
        .I_ch1_data_i_B                  (                             ),
        .I_ch1_data_q_B                  (                             ),
        .I_ch_data_en_B                  (1'b0                             ),                
        .O_A_B_ch0_phase_diff          (    ),
        .O_A_ch0_ch1_phase_diff        (S_A_ch0_ch1_phase_diff),
        .O_B_ch0_ch1_phase_diff        ()
    );
*/
DAC_Interface #
    (
        .CMOS_LVDS                 (CMOS_LVDS                                )
    )
    DAC_Interface_U(
    .I_sys_clk                     (O_SYS_CLK                                ),              
    //.I_bbp_clk                     (S_RX_PCLK                                ),   //For Simulation        
    .I_bbp_clk                     (S_DATA_CLK_D0                            ), //For Implement
    .I_qec_clk                     (S_QEC_CLK_tmp                                ),
    .I_reset_n                     (S_RESETB_FP                              ),
    .I_BBP_MODE                    (S_BBP_MODE                               ),
    .I_dac_chan_sel                (S_dac_chan_sel                           ),
    .I_FB_CLK_EN                   (S_FB_CLK_EN                              ),
    .I_TX_FRAME_EN                 (S_TX_FRAME_EN                            ),
    .swap_port_sel                 (swap_port_sel                            ),

    .I_dac_test                    (16'b0                                    ),
    .I_dac_control                 ({1'b0,S_dac_control[2:0]}                ),
    .I_source_sel                  (S_dac_source                             ),     //1:CPU_DDR   0:FPGA_BRAM
    .I_prbs_seq_Q_key              (S_prbs_seq_Q_key                         ),

    .O_input_ready                 (S_dac_ready                              ),
    .I_data_i                      (S_rx_fir_bypsss ? S_dac_data_i   : {4'b0,S_data_out_i[15],S_data_out_i[10:0]}),     //RX_ADC  or RX_ADC  & RX_Filter
    .I_data_q                      (S_rx_fir_bypsss ? S_dac_data_q   : {4'b0,S_data_out_q[15],S_data_out_q[10:0]}),     //RX_ADC  or RX_ADC  & RX_Filter
    .I_data_en                     (S_rx_fir_bypsss ? S_dac_data_en  : S_data_out_i_en ),                               //RX_ADC  or RX_ADC  & RX_Filter
    .I_data_ch0_ch1                (S_data_ch0_ch1                            ),
    .I_data1_i                     (S_tx_fir_bypsss ? S_dac_data1_i  : {4'b0,S_dac_data2_i[15],S_dac_data2_i[10:0]}),   //TX_BRAM or TX_BRAM & TX_Filter
    .I_data1_q                     (S_tx_fir_bypsss ? S_dac_data1_q  : {4'b0,S_dac_data2_q[15],S_dac_data2_q[10:0]}),   //TX_BRAM or TX_BRAM & TX_Filter
    .I_data1_en                    (S_tx_fir_bypsss ? S_dac_data1_en : S_dac_data2_en  ),                               //TX_BRAM or TX_BRAM & TX_Filter
    .I_data1_ch0_ch1               (S_data1_ch0_ch1                          ),
    
    .I_data2                       (S_dac_data3                              ),                                         //CPU DDR
    .I_data2_en                    (S_dac_data3_en                           ),                                         //CPU DDR
    .O_fifo64_data_count           (S_fifo64_data_tx_count                   ),                                         //CPU DDR
    
    .O_qec_data_out_i              (S_tx_qec_data_out_i                      ),
    .O_qec_data_out_q              (S_tx_qec_data_out_q                      ),
    .I_qec_data_in_i               (S_tx_qec_data_in_i                       ),
    .I_qec_data_in_q               (S_tx_qec_data_in_q                       ),

    .O_P1_DATA12                   (S_TX_PDATA12                             ),
    .O_P1_DATA12_1                 (S_TX_PDATA12_1                           ),
    .O_P1_DATA24                   (S_TX_PDATA24                             ),
    .O_P1_FRAME                    (S_TX_PFRAME                              ),
    .O_P1_FRAME_1                  (S_TX_PFRAME_1                            ),
    .O_TX_CLK                      (S_FB_CLK                                 ),

    .I_TDD_Control                 (S_TDD_Control                            ),
    .O_ensm_pin_control            (S_ensm_pin_control_tx                    ),
    .O_wr_data_count               (S_wr_data_count                          ),
    .I_prbs_start                  (S_prbs_start[1]                          ),
    .O_prbs_error_counter1         (S_prbs_error_counter1                    )
    );

/*
FILTER_TOP FILTER_TOP_U (
    .I_sys_clk                     (O_SYS_CLK                                ), //50M  CLK
    .I_sys_clk1                    (S_FCLK_CLK1                              ), //62.5M CLK
    .I_reset_n                     (I_reset_n                                ),
    .I_reset_n1                    (S_RESETB_FP                              ),
                         
    .I_MM_wr_pulse                 (S_MM_wr_pulse                            ),
    .I_MM_rd_pulse                 (S_MM_rd_pulse                            ),
    .I_MM_address                  (S_MM_address                             ),
    .I_MM_write_data               (S_MM_write_data                          ),
    .O_MM_read_data                (S_MM_read_data3                          ),

    //RX_Filters                        
    .I_data_in_i_en                (S_adc_data_en                            ),  
    .I_data_in_q_en                (S_adc_data_en                            ),  
    .I_data_in_i                   ({{4{S_adc_data_i[11]}},S_adc_data_i[11:0]}),   
    .I_data_in_q                   ({{4{S_adc_data_q[11]}},S_adc_data_q[11:0]}),   
    .O_data_out_i_en               (S_data_out_i_en                          ),
    .O_data_out_q_en               (S_data_out_q_en                          ),
    .O_data_out_i                  (S_data_out_i                             ),   
    .O_data_out_q                  (S_data_out_q                             ),

    //TX_Filters             
    .I_tx_data_in_en               (S_txfir_sel ? S_data_out_i_en : S_dac_data1_en                              ), //RX_ADC & RX_Filter or TX_BRAM
    .I_tx_data_in_i                (S_txfir_sel ? S_data_out_i    : {{4{S_dac_data1_i[11]}},S_dac_data1_i[11:0]}), //RX_ADC & RX_Filter or TX_BRAM
    .I_tx_data_in_q                (S_txfir_sel ? S_data_out_q    : {{4{S_dac_data1_q[11]}},S_dac_data1_q[11:0]}), //RX_ADC & RX_Filter or TX_BRAM
    .O_tx_data_out_en              (S_dac_data2_en                           ), 
    .O_tx_data_out_i               (S_dac_data2_i                            ),   
    .O_tx_data_out_q               (S_dac_data2_q                            )  
    );  

assign  S_test =  {|S_data_out_i, |S_data_out_q,S_data_out_i_en,S_data_out_q_en};

    rx_qec_blind_est    U0_rx_qec_blind_est(
        .clk                            (S_QEC_CLK_tmp),
        .fsm_clk                        (S_QEC_CLK_tmp),
        .rst_n                          (S_RESETB_TRACK),
        .din_i                          ({{5{S_ch0_out_i[11]}},S_ch0_out_i[10:0]}),//through QEC or not ?
        .din_q                          ({{5{S_ch0_out_q[11]}},S_ch0_out_q[10:0]}),
        .flg_agc_ena                    (O_ENABLE & (~O_TXNRX)),//Connect to CTRL-IN ENABLE & TRXEN
        .pls_gain_change                (I_CTRL_OUT0),//Connect to CTRL-PIN OUT
        .cfg_qec_est_ena                (S_ch0_cfg_qec_est_ena            ),
        .cfg_qec_est_tdd_delay          (S_ch0_cfg_qec_est_tdd_delay      ),
        .cfg_qec_est_accu_num           (S_ch0_cfg_qec_est_accu_num       ),
        .cfg_qec_est_dc_mode            (S_ch0_cfg_qec_est_dc_mode        ),
        .cfg_qec_est_dc_len             (S_ch0_cfg_qec_est_dc_len         ),
        .cfg_qec_est_gain_delay_mode    (S_ch0_cfg_qec_est_gain_delay_mode), 
        .cfg_qec_est_gain_delay_len     (S_ch0_cfg_qec_est_gain_delay_len ),
        .cfg_qec_info_select            (S_ch0_cfg_qec_info_select        ),
        .rpt_qec_flg_est_valid          (S_ch0_rpt_qec_flg_est_valid      ),
        .rpt_qec_flg_gain_chg           (S_ch0_rpt_qec_flg_gain_chg       ),
        .rpt_qec_flg_tdd                (S_ch0_rpt_qec_flg_tdd            ),
        .rpt_qec_mag_ratio              (S_ch0_rpt_qec_mag_ratio          ),
        .rpt_qec_ph_error               (S_ch0_rpt_qec_ph_error           ),
        .rpt_qec_dc_remain_i            (S_ch0_rpt_qec_dc_remain_i        ),
        .rpt_qec_dc_remain_q            (S_ch0_rpt_qec_dc_remain_q        ),
        .rpt_qec_info                   (S_ch0_rpt_qec_info               ),
        .rpt_qec_power_num              (S_ch0_rpt_qec_power_num          ) 
    );

    rx_qec_blind_est    U1_rx_qec_blind_est(
        .clk                            (S_QEC_CLK_tmp),
        .fsm_clk                        (S_QEC_CLK_tmp),
        .rst_n                          (S_RESETB_TRACK),
        .din_i                          ({{5{S_ch1_out_i[11]}},S_ch1_out_i[10:0]}),
        .din_q                          ({{5{S_ch1_out_q[11]}},S_ch1_out_q[10:0]}),
        .flg_agc_ena                    (O_ENABLE & (~O_TXNRX)),//Connect to CTRL-IN ENABLE & TRXEN
        .pls_gain_change                (I_CTRL_OUT0),//Connect to CTRL-PIN OUT
        .cfg_qec_est_ena                (S_ch1_cfg_qec_est_ena            ),
        .cfg_qec_est_tdd_delay          (S_ch1_cfg_qec_est_tdd_delay      ),
        .cfg_qec_est_accu_num           (S_ch1_cfg_qec_est_accu_num       ),
        .cfg_qec_est_dc_mode            (S_ch1_cfg_qec_est_dc_mode        ),
        .cfg_qec_est_dc_len             (S_ch1_cfg_qec_est_dc_len         ),
        .cfg_qec_est_gain_delay_mode    (S_ch1_cfg_qec_est_gain_delay_mode), 
        .cfg_qec_est_gain_delay_len     (S_ch1_cfg_qec_est_gain_delay_len ),
        .cfg_qec_info_select            (S_ch1_cfg_qec_info_select        ),
        .rpt_qec_flg_est_valid          (S_ch1_rpt_qec_flg_est_valid      ),
        .rpt_qec_flg_gain_chg           (S_ch1_rpt_qec_flg_gain_chg       ),
        .rpt_qec_flg_tdd                (S_ch1_rpt_qec_flg_tdd            ),
        .rpt_qec_mag_ratio              (S_ch1_rpt_qec_mag_ratio          ),
        .rpt_qec_ph_error               (S_ch1_rpt_qec_ph_error           ),
        .rpt_qec_dc_remain_i            (S_ch1_rpt_qec_dc_remain_i        ),
        .rpt_qec_dc_remain_q            (S_ch1_rpt_qec_dc_remain_q        ),
        .rpt_qec_info                   (S_ch1_rpt_qec_info               ),
        .rpt_qec_power_num              (S_ch1_rpt_qec_power_num          ) 
    );
*/
generate
if(CMOS_LVDS == 0)
begin : CMOS_0125A_2
    //assign  S_agc_ena_fsm = 1'b1;

   BUFGMUX_CTRL BUFGMUX_CTRL_inst0 (
      .O(S_QEC_CLK_tmp1),   // 1-bit output: Clock output
      .I0(S_DATA_CLK_D1), // 1-bit input: Clock input (S=0)
      .I1(S_DATA_CLK_D0), // 1-bit input: Clock input (S=1)
      .S(S_clk_sel[1])// 1-bit input: Clock select
   );
   
   BUFGMUX_CTRL BUFGMUX_CTRL_inst (
      .O(S_QEC_CLK_tmp),   // 1-bit output: Clock output
      .I0(S_QEC_CLK), // 1-bit input: Clock input (S=0)
      .I1(S_QEC_CLK_tmp1), // 1-bit input: Clock input (S=1)
      .S(S_clk_sel[0])// 1-bit input: Clock select
   );

end
else if(CMOS_LVDS == 1)
begin : CMOS_67_2
    //assign  S_agc_ena_fsm = 1'b1;
    assign  S_QEC_CLK_tmp = S_DATA_CLK_D0;
end
else if(CMOS_LVDS == 2)
begin : LVDS_3489_2
    //assign  S_agc_ena_fsm = S_BBP_MODE34 ? 1'b1 : S_agc_en;
            
//   BUFGMUX_CTRL BUFGMUX_CTRL_inst0 (
//      .O(S_QEC_CLK_tmp1),   // 1-bit output: Clock output
//      .I0(S_DATA_CLK_D1), // 1-bit input: Clock input (S=0)
//      .I1(S_DATA_CLK_D0), // 1-bit input: Clock input (S=1)
//      .S(S_clk_sel[1])// 1-bit input: Clock select
//   );
     
//   BUFGMUX_CTRL BUFGMUX_CTRL_inst (
//      .O(S_QEC_CLK_tmp),   // 1-bit output: Clock output
//      .I0(S_QEC_CLK), // 1-bit input: Clock input (S=0)
//      .I1(S_QEC_CLK_tmp1), // 1-bit input: Clock input (S=1)
//      .S(S_clk_sel[0])// 1-bit input: Clock select
//   );
`ifdef ANLOGIC_DR1

// seln/cen/drct 都是 [1:0]
wire [1:0] seln_lvl1;
wire [1:0] seln_lvl0;

// 低有效 one-hot 选择：
// 选 clkin[0] => seln = 2'b10（seln[0]=0）
// 选 clkin[1] => seln = 2'b01（seln[1]=0）
//
// 第一级：S=0 选 I0=D1(放在 clkin[0])；S=1 选 I1=D0(放在 clkin[1])
assign seln_lvl1 = (S_clk_sel[1]) ? 2'b01 : 2'b10;

// 第二级：S=0 选 I0=QEC(放在 clkin[0])；S=1 选 I1=tmp1(放在 clkin[1])
assign seln_lvl0 = (S_clk_sel[0]) ? 2'b01 : 2'b10;

DR1_PHY_GCLK u_gclk_mux_lvl1 (
    .clkin ({S_DATA_CLK_D0, S_DATA_CLK_D1}), // clkin[1]=D0, clkin[0]=D1
    .seln  (seln_lvl1),
    .cen   (2'b00),      // 低有效：全使能
    .drct  (2'b00),      // 无毛刺切换（切换时会丢一个下降沿）
    .clkout(S_QEC_CLK_tmp1)
);

DR1_PHY_GCLK u_gclk_mux_lvl0 (
    .clkin ({S_QEC_CLK_tmp1, S_QEC_CLK}),    // clkin[1]=tmp1, clkin[0]=QEC
    .seln  (seln_lvl0),
    .cen   (2'b00),
    .drct  (2'b00),      // 无毛刺切换
    .clkout(S_QEC_CLK_tmp)
);

`else

BUFGMUX_CTRL BUFGMUX_CTRL_inst0 (
   .O (S_QEC_CLK_tmp1),
   .I0(S_DATA_CLK_D1),
   .I1(S_DATA_CLK_D0),
   .S (S_clk_sel[1])
);

BUFGMUX_CTRL BUFGMUX_CTRL_inst (
   .O (S_QEC_CLK_tmp),
   .I0(S_QEC_CLK),
   .I1(S_QEC_CLK_tmp1),
   .S (S_clk_sel[0])
);

`endif
       
    //always @(posedge S_DATA_CLK_D0 or negedge S_RESETB_FP)
    //begin
    //    if(~S_RESETB_FP) begin
    //        S_enable_1d <= 1'b0;
    //        S_enable_2d <= 1'b0;
    //        S_enable_3d <= 1'b0;
    //        S_wait_to_alert_1d <= 1'b0;
    //        S_wait_to_alert_2d <= 1'b0;
    //    end else begin
    //        S_enable_1d <= O_ENABLE;
    //        S_enable_2d <= S_enable_1d;
    //        S_enable_3d <= S_enable_2d;
    //        S_wait_to_alert_1d <= S_wait_to_alert;
    //        S_wait_to_alert_2d <= S_wait_to_alert_1d;
    //    end
    //end
    //
    //assign  S_enable_r = ((~S_enable_3d)& ( S_enable_2d)) ? 1'b1 : 1'b0 ;
    ////assign  S_enable_f = (( S_enable_3d)& (~S_enable_2d)) ? 1'b1 : 1'b0 ;
    //
    //always @(posedge S_DATA_CLK_D0 or negedge S_RESETB_FP)
    //begin
    //    if(~S_RESETB_FP) begin
    //        S_agc_en <= 1'b0;
    //    //end else if((S_agc_en == 1'b0) && (S_enable_r == 1'b1) && (O_TXNRX == 1'b0)) begin
    //    //    S_agc_en <= 1'b1;
    //    end else if((S_wait_to_alert_2d == 1'b1) &&(S_enable_r == 1'b1) && (O_TXNRX == 1'b0)) begin
    //        S_agc_en <= ~S_agc_en;
    //    //end else if((S_agc_en == 1'b1) && (S_enable_f == 1'b1) && (O_TXNRX == 1'b0)) begin
    //    //    S_agc_en <= 1'b0;
    //    end
    //end
  
end
else// if(CMOS_LVDS == 4)
begin : CMOS_BC_2
    //assign  S_agc_ena_fsm = 1'b1;
    //assign  S_QEC_CLK_tmp = S_DATA_CLK_D0;//CMOS_B
     
   BUFGMUX_CTRL BUFGMUX_CTRL_inst (
      .O(S_QEC_CLK_tmp),   // 1-bit output: Clock output
      .I0(S_DATA_CLK_D0), // 1-bit input: Clock input (S=0)
      .I1(S_QEC_CLK), // 1-bit input: Clock input (S=1)
      .S(S_clk_sel[0])// 1-bit input: Clock select
   );
   
end
endgenerate
/*    
    dc_tracking U0_DC_TRACKING(
        .clk                            (S_QEC_CLK_tmp),//input      [ 0: 0]
        .fsm_clk                        (S_QEC_CLK_tmp),//input      [ 0: 0]
        .rst_n                          (S_RESETB_FP),//input      [ 0: 0]
        .din_i                          (S_ch0_out_i),//input      [11: 0]
        .din_q                          (S_ch0_out_q),//input      [11: 0]
        .dout_i                         (S_ch0_in_i ),//output reg [11: 0]
        .dout_q                         (S_ch0_in_q ),//output reg [11: 0]
        .agc_ena_fsm                    (S_agc_ena_fsm            ),//input      [ 0: 0]
        .cfg_dc_tracking_ena            (S_ch0_cfg_dc_tracking_ena    ),//input      [ 0: 0]
        .cfg_acc_num                    (S_ch0_cfg_acc_num            ),//input      [ 1: 0]
        .cfg_fast_settle_num            (S_ch0_cfg_fast_settle_num    ),//input      [ 7: 0]
        .cfg_fast_settle_coeff          (S_ch0_cfg_fast_settle_coeff  ),//input      [ 3: 0]
        .cfg_slow_settle_coeff          (S_ch0_cfg_slow_settle_coeff  ),//input      [ 3: 0]
        .cfg_read_dc_result             (S_ch0_cfg_read_dc_result     ),//input      [ 0: 0]
        .rpt_dc_result_i                (S_ch0_rpt_dc_result_i        ),//output reg [13: 0]
        .rpt_dc_result_q                (S_ch0_rpt_dc_result_q        ),//output reg [13: 0]
        .rpt_dc_tracking_state          (S_ch0_rpt_dc_tracking_state  ),//output     [ 0: 0]
        .cfg_slow_settle_num            (S_ch0_cfg_slow_settle_num    ),//input      [7:0]  
        .dc_fast_slow_restart_en        (S_ch0_dc_fast_slow_restart_en),//input             
        .dc_i_th                        (S_ch0_dc_i_th                ),//input      [15:0] 
        .dc_q_th                        (S_ch0_dc_q_th                ),//input      [15:0] 
        .vio_cnt_th                     (S_ch0_vio_cnt_th             ),//input      [7:0]  
        .vio_cnt_rpt                    (S_ch0_vio_cnt_rpt            ) //output     [7:0]  
    );
     
    dc_tracking U1_DC_TRACKING(
        .clk                            (S_QEC_CLK_tmp),//input      [ 0: 0]
        .fsm_clk                        (S_QEC_CLK_tmp),//input      [ 0: 0]
        .rst_n                          (S_RESETB_FP),//input      [ 0: 0]
        .din_i                          (S_ch1_out_i),//input      [11: 0]
        .din_q                          (S_ch1_out_q),//input      [11: 0]
        .dout_i                         (S_ch1_in_i ),//output reg [11: 0]
        .dout_q                         (S_ch1_in_q ),//output reg [11: 0]
        .agc_ena_fsm                    (S_agc_ena_fsm            ),//input      [ 0: 0]
        .cfg_dc_tracking_ena            (S_ch1_cfg_dc_tracking_ena    ),//input      [ 0: 0]
        .cfg_acc_num                    (S_ch1_cfg_acc_num            ),//input      [ 1: 0]
        .cfg_fast_settle_num            (S_ch1_cfg_fast_settle_num    ),//input      [ 7: 0]
        .cfg_fast_settle_coeff          (S_ch1_cfg_fast_settle_coeff  ),//input      [ 3: 0]
        .cfg_slow_settle_coeff          (S_ch1_cfg_slow_settle_coeff  ),//input      [ 3: 0]
        .cfg_read_dc_result             (S_ch1_cfg_read_dc_result     ),//input      [ 0: 0]        
        .rpt_dc_result_i                (S_ch1_rpt_dc_result_i        ),//output reg [13: 0]
        .rpt_dc_result_q                (S_ch1_rpt_dc_result_q        ),//output reg [13: 0]
        .rpt_dc_tracking_state          (S_ch1_rpt_dc_tracking_state  ),//output     [ 0: 0]
        .cfg_slow_settle_num            (S_ch1_cfg_slow_settle_num    ),//input      [7:0]  
        .dc_fast_slow_restart_en        (S_ch1_dc_fast_slow_restart_en),//input             
        .dc_i_th                        (S_ch1_dc_i_th                ),//input      [15:0]  
        .dc_q_th                        (S_ch1_dc_q_th                ),//input      [15:0]  
        .vio_cnt_th                     (S_ch1_vio_cnt_th             ),//input      [7:0]   
        .vio_cnt_rpt                    (S_ch1_vio_cnt_rpt            ) //output     [7:0]  
    );
    
   xpm_cdc_pulse #(
      .DEST_SYNC_FF(2),   // DECIMAL; range: 2-10
      .INIT_SYNC_FF(0),   // DECIMAL; 0=disable simulation init values, 1=enable simulation init values
      .REG_OUTPUT(0),     // DECIMAL; 0=disable registered output, 1=enable registered output
      .RST_USED(0),       // DECIMAL; 0=no reset, 1=implement reset
      .SIM_ASSERT_CHK(0)  // DECIMAL; 0=disable simulation messages, 1=enable simulation messages
   )
   xpm_cdc_pulse_start_p (
      .dest_pulse(S_start_p_QEC_CLK), // 1-bit output: Outputs a pulse the size of one dest_clk period when a pulse
                               // transfer is correctly initiated on src_pulse input. This output is
                               // combinatorial unless REG_OUTPUT is set to 1.

      .dest_clk(S_QEC_CLK_tmp),     // 1-bit input: Destination clock.
      .dest_rst(~S_reset_n),     // 1-bit input: optional; required when RST_USED = 1
      .src_clk(O_SYS_CLK),       // 1-bit input: Source clock.
      .src_pulse(S_start_p),   // 1-bit input: Rising edge of this signal initiates a pulse transfer to the
                               // destination clock domain. The minimum gap between each pulse transfer must be
                               // at the minimum 2*(larger(src_clk period, dest_clk period)). This is measured
                               // between the falling edge of a src_pulse to the rising edge of the next
                               // src_pulse. This minimum gap will guarantee that each rising edge of src_pulse
                               // will generate a pulse the size of one dest_clk period in the destination
                               // clock domain. When RST_USED = 1, pulse transfers will not be guaranteed while
                               // src_rst and/or dest_rst are asserted.

      .src_rst(~S_reset_n)        // 1-bit input: optional; required when RST_USED = 1
   );

    phase_det U_PHASE_DET (
    .clk        (S_QEC_CLK_tmp),//input  wire          
    .resetn     (S_RESETB_FP),//input  wire          
    .start_p    (S_start_p_QEC_CLK  ),//input  wire         
    .finish     (S_phase_det_finish_QEC_CLK ),//output wire             
    .len        (S_phase_det_len    ),//input  wire [15:0]  
    .cos_k      (S_cos_k   ),//input  wire [11:0]   
    .sin_k      (S_sin_k   ),//input  wire [11:0]   
    .ch1_i      (S_ch0_in_i),//input  wire [11:0]   
    .ch1_q      (S_ch0_in_q),//input  wire [11:0]   
    .ch2_i      (S_ch1_in_i),//input  wire [11:0]   
    .ch2_q      (S_ch1_in_q),//input  wire [11:0]   
    .ch1_res_i  (S_ch0_res_i),//output wire [15:0]  
    .ch1_res_q  (S_ch0_res_q),//output wire [15:0]  
    .ch2_res_i  (S_ch1_res_i),//output wire [15:0]  
    .ch2_res_q  (S_ch1_res_q) //output wire [15:0]  
    );
*/    
generate
if(0)
begin : QEC_Module
    wire   [7:0]     S_reg_rdata3          ;
    wire             S_reg_wr              ;
    wire             S_reg_wvld3           ;
    wire   [9:0]     S_reg_addr3           ;
    wire   [7:0]     S_reg_wdata           ;
    spi_intf spi_intf_U (
        .spi_clk                       (S_F_SPI_CLK                              ),           
        .spi_clk_inv                   (~S_F_SPI_CLK                             ),               
        .spi_rstn                      (S_RESETB_QEC                             ),            
        .sys_rstn                      (S_RESETB_QEC                             ),            
        .spi_enb                       (S_SPI_SEL[0] & S_SPI_SEL[2] ? S_F_SPI_EN : 1'b1),           
        .spi_di                        (S_F_SPI_MOSI                             ),          
        .spi_do                        (S_F_SPI_SOMI                             ),          
        .reg_rdata3                    (S_reg_rdata3                             ),              
        .reg_wr                        (S_reg_wr                                 ),          
        .reg_wvld3                     (S_reg_wvld3                              ),             
        .reg_addr3                     (S_reg_addr3                              ),             
        .reg_wdata                     (S_reg_wdata                              )              
    );

    txrxiq_top txrxiq_top_U(
        .rstn                          (S_RESETB_QEC                             ),  
        .tx_flt_rstn                   (S_RESETB_QEC                             ),                   
        .rx_flt_rstn                   (S_RESETB_QEC                             ),  
        .se                            (1'b0                                     ),  
        .tx_fir_clk                    (S_QEC_CLK                                ),                   
        .rx_fir_clk                    (S_QEC_CLK                                ),                   
        .tx_si_i                       (S_tx_qec_data_out_i[11:0]                ),                
        .tx_sq_i                       (S_tx_qec_data_out_q[11:0]                ),                
        .tx_si_o                       (S_tx_qec_data_in_i                       ),                
        .tx_sq_o                       (S_tx_qec_data_in_q                       ),                

        .rx_si_i                       (S_rx_qec_data_out_i[14:0]                ), 
        .rx_sq_i                       (S_rx_qec_data_out_q[14:0]                ), 
        .rx_si_o                       (S_rx_qec_data_in_i[11:0]                 ), 
        .rx_sq_o                       (S_rx_qec_data_in_q[11:0]                 ), 

        .rx_flt_gain_opt               (2'b0                                     ),               
        .spi_clk_inv                   (~S_F_SPI_CLK                             ),           
        .spi_rst_n                     (S_RESETB_QEC                             ),           
        .spi_rw                        (S_reg_wr                                 ),      
        .spi_valid                     (S_reg_wvld3                              ),         
        .spi_addr                      (S_reg_addr3                              ),        
        .spi_din                       (S_reg_wdata                              ),       
        .spi_dout                      (S_reg_rdata3                             ),        

        .ppl_addr                      (8'd0                                     ),       
        .ppl_din                       (16'd0                                    ),      
        .ppl_write                     (1'd0                                     ),        
        .fsm_clk                       (S_QEC_CLK                                )       
    );
    end
endgenerate

endmodule

