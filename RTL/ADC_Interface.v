`define ANLOGIC_DR1 1
module ADC_Interface
    #(
         parameter   CMOS_LVDS   =  0
     )
     (
         input               I_sys_clk            ,
         input               I_bbp_clk            ,
         input               I_qec_clk            ,
         input               I_reset_n            ,
         input               I_fifo_reset         ,


         input               swap_port_sel        ,
         input        [11:0] I_P0_DATA            ,
         input        [11:0] I_P0_DATA_1          ,
         input               I_RX_FRAME           ,
         input        [ 3:0] I_BBP_MODE           ,
         input        [ 1:0] I_adc_chan_sel       ,
         input               I_READ_EN            ,
         input        [ 2:0] RX1_DATA_SEL       ,
         input        [ 2:0] RX2_DATA_SEL       ,

         output       [15:0] O_data_i             ,
         output       [15:0] O_data_q             ,
         output              O_data_en            ,
         output              O_data_ch0_ch1       ,//0 表示ch1,1表示ch2

         output       [11:0] O_ch0_data_i         ,
         output       [11:0] O_ch0_data_q         ,
         output       [11:0] O_ch1_data_i         ,
         output       [11:0] O_ch1_data_q         ,
         output              O_ch_data_en            ,
         output       [11:0] O_dbg_p0_data_i      ,
         output       [11:0] O_dbg_p0_data_q      ,

         input               I_fifo64_read_en     ,
         output       [63:0] O_fifo64_read_data   ,
         output  reg         O_fifo64_read_data_en,
         output       [10:0] O_fifo64_data_count  ,

         output       [15:0] O_qec_data_out_i     ,
         output       [15:0] O_qec_data_out_q     ,
         input        [15:0] I_qec_data_in_i      ,
         input        [15:0] I_qec_data_in_q      ,

         //output       [11:0] O_ch0_out_i  ,
         //output       [11:0] O_ch0_out_q  ,
         //output       [11:0] O_ch1_out_i  ,
         //output       [11:0] O_ch1_out_q  ,
         //input        [11:0] I_ch0_in_i  ,
         //input        [11:0] I_ch0_in_q  ,
         //input        [11:0] I_ch1_in_i  ,
         //input        [11:0] I_ch1_in_q  ,

         input        [ 1:0] I_adda_loopback      ,
         input        [ 1:0] I_TDD_Control        ,
         input        [31:0] I_period_counter     ,
         input        [31:0] I_TXNRX_R_counter1   ,
         input        [31:0] I_TXNRX_R_counter2   ,
         input        [31:0] I_TXNRX_R_counter3   ,
         input        [31:0] I_TXNRX_R_counter4   ,
         input        [31:0] I_TXNRX_R_counter5   ,
         input        [31:0] I_TXNRX_R_counter6   ,
         input        [31:0] I_TXNRX_R_counter7   ,
         input        [31:0] I_TXNRX_R_counter8   ,
         input        [31:0] I_TXNRX_F_counter1   ,
         input        [31:0] I_TXNRX_F_counter2   ,
         input        [31:0] I_TXNRX_F_counter3   ,
         input        [31:0] I_TXNRX_F_counter4   ,
         input        [31:0] I_TXNRX_F_counter5   ,
         input        [31:0] I_TXNRX_F_counter6   ,
         input        [31:0] I_TXNRX_F_counter7   ,
         input        [31:0] I_TXNRX_F_counter8   ,
         input        [31:0] I_ENABLE_R_counter1  ,
         input        [31:0] I_ENABLE_R_counter2  ,
         input        [31:0] I_ENABLE_R_counter3  ,
         input        [31:0] I_ENABLE_R_counter4  ,
         input        [31:0] I_ENABLE_R_counter5  ,
         input        [31:0] I_ENABLE_R_counter6  ,
         input        [31:0] I_ENABLE_R_counter7  ,
         input        [31:0] I_ENABLE_R_counter8  ,
         input        [31:0] I_ENABLE_F_counter1  ,
         input        [31:0] I_ENABLE_F_counter2  ,
         input        [31:0] I_ENABLE_F_counter3  ,
         input        [31:0] I_ENABLE_F_counter4  ,
         input        [31:0] I_ENABLE_F_counter5  ,
         input        [31:0] I_ENABLE_F_counter6  ,
         input        [31:0] I_ENABLE_F_counter7  ,
         input        [31:0] I_ENABLE_F_counter8  ,

         output reg   [ 1:0] O_ensm_pin_control   ,
         input        [ 1:0] I_ensm_pin_control   ,
         output       [ 7:0] O_rd_data_count      ,
         (* keep = "true" *)output              O_fifo64_overflow    ,

         input        [2:0]  I_prbs_start         ,
         output       [1:0]  O_ch0_check_status       ,
         output       [16:0] O_ch0_matched_counter    ,
         output       [1:0]  O_ch1_check_status       ,
         output       [16:0] O_ch1_matched_counter    ,
         output       [31:0] O_prbs_error_counter3
     );

    reg   [ 3:0]    S_BBP_MODE   ;
    reg   [ 1:0]    S_adc_chan_sel   ;
    reg   [ 1:0]    S_ensm_pin_control   ;

    wire   [15:0]    S_fifo0_write_data_i    ;
    wire   [15:0]    S_fifo0_write_data_q    ;
    wire   [15:0]    S_fifo1_write_data_i    ;
    wire   [15:0]    S_fifo1_write_data_q    ;
    reg   [15:0]    S_fifo_write_data_i    ;// synthesis MARK_DEBUG = true
    reg   [15:0]    S_fifo_write_data_q    ;// synthesis MARK_DEBUG = true
    reg   [15:0]    S_fifo_write_data_ii   ;
    reg   [15:0]    S_fifo_write_data_qq   ;
    reg             S_fifo_write_en        ;// synthesis MARK_DEBUG = true
    reg             S_fifo0_write_en        ;// synthesis MARK_DEBUG = true
    reg             S_fifo1_write_en        ;// synthesis MARK_DEBUG = true
    reg   [15:0]    S_fifo0_write_data_i_dff0   ;
    reg   [15:0]    S_fifo0_write_data_q_dff0   ;
    reg   [15:0]    S_fifo1_write_data_i_dff0   ;
    reg   [15:0]    S_fifo1_write_data_q_dff0   ;
    reg             S_fifo0_write_en_dff0        ;
    reg             S_fifo1_write_en_dff0        ;
    reg             S_fifo_write_en_tmp        ;// synthesis MARK_DEBUG = true
    reg   [15:0]    S_fifo0_write_data_i_dff1   ;
    reg   [15:0]    S_fifo0_write_data_q_dff1   ;
    reg   [15:0]    S_fifo0_write_data_i_dff2   ;
    reg   [15:0]    S_fifo0_write_data_q_dff2   ;
    reg   [15:0]    S_fifo0_write_data_i_dff3   ;
    reg   [15:0]    S_fifo0_write_data_q_dff3   ;
    reg   [15:0]    S_fifo0_write_data_i_dff4   ;
    reg   [15:0]    S_fifo0_write_data_q_dff4   ;
    reg   [15:0]    S_fifo0_write_data_i_dff5   ;
    reg   [15:0]    S_fifo0_write_data_q_dff5   ;
    reg   [15:0]    S_fifo0_write_data_i_dff6   ;
    reg   [15:0]    S_fifo0_write_data_q_dff6   ;
    reg   [15:0]    S_fifo0_write_data_i_dff7   ;
    reg   [15:0]    S_fifo0_write_data_q_dff7   ;

    reg   [15:0]    S_fifo1_write_data_i_dff1   ;
    reg   [15:0]    S_fifo1_write_data_q_dff1   ;
    reg   [15:0]    S_fifo1_write_data_i_dff2   ;
    reg   [15:0]    S_fifo1_write_data_q_dff2   ;
    reg   [15:0]    S_fifo1_write_data_i_dff3   ;
    reg   [15:0]    S_fifo1_write_data_q_dff3   ;
    reg   [15:0]    S_fifo1_write_data_i_dff4   ;
    reg   [15:0]    S_fifo1_write_data_q_dff4   ;
    reg   [15:0]    S_fifo1_write_data_i_dff5   ;
    reg   [15:0]    S_fifo1_write_data_q_dff5   ;
    reg   [15:0]    S_fifo1_write_data_i_dff6   ;
    reg   [15:0]    S_fifo1_write_data_q_dff6   ;
    reg   [15:0]    S_fifo1_write_data_i_dff7   ;
    reg   [15:0]    S_fifo1_write_data_q_dff7   ;
    reg   [ 2:0]    r_RX1_DATA_SEL   ;
    reg   [ 2:0]    r_RX2_DATA_SEL   ;
    reg   [15:0]    S_fifo_write_data_i_tmp   ;
    reg   [15:0]    S_fifo_write_data_q_tmp   ;
    reg   [15:0]    S_fifo1_write_data_i_tmp   ;
    reg   [15:0]    S_fifo1_write_data_q_tmp   ;

    reg             S_data_fifo_read_en    ;

    wire            S_data_fifo_empty      ;
    wire            S_data_fifo_wr_rst_busy ;
    wire  [49:0]    S_data_fifo_data       ;
    wire  [49:0]    S_data_fifo_datadata   ;
    reg             S_data_fifo_data_en    ;
    wire  [7:0]     S_rd_data_count        ;
    wire  [7:0]     S_wr_data_count        ;

    wire            S_data_qec_fifo_empty  ;
    wire  [7:0]     S_rd_data_qec_count    ;
    wire  [7:0]     S_wr_data_qec_count    ;
    reg             S_data_qec_fifo_read_en;
    reg             S_data_qec_fifo_data_en;
    wire  [49:0]    S_data_qec_fifo_data   ;

    //reg             S_data_fifo0_read_en    ;
    wire  [7:0]     S_fifo0_rd_data_count   ;
    wire  [49:0]    S_data_fifo0_data       ;
    wire  [49:0]    S_data_fifo1_data       ;
    reg             S_fifo_sel              ;
    wire            S_data_dc_fifo0_read_en ;
    wire            S_data_dc_fifo0_empty   ;
    wire  [49:0]    S_data_dc_fifo0_data    ;
    wire            S_data_dc_fifo1_read_en ;
    wire            S_data_dc_fifo1_empty   ;
    wire  [49:0]    S_data_dc_fifo1_data    ;
    reg             S_data_fifo0_data_en    ;
    reg             S_data_fifo1_data_en    ;
    reg             S_ch_int  ;
    reg             S_data_dc_fifo_data_en  ;
    reg   [49:0]    S_data_dc_fifo_data    ;

    reg             S_ch_sel               ;
    reg             S_ch0_data_valid       ;
    reg             S_ch1_data_valid       ;

    reg   [15:0]    S_data_i               ;
    reg   [15:0]    S_data_q               ;
    reg             S_data_en              ;
    reg             S_data_ch0_ch1          ;
    reg   [15:0]    S_data_ii              ;
    reg   [15:0]    S_data_qq              ;
    reg             S_data_enen            ;

    reg   [11:0]    S_ch0_data_i           ;
    reg   [11:0]    S_ch0_data_q           ;
    reg             S_ch0_data_en          ;
    reg   [11:0]    S_ch1_data_i           ;
    reg   [11:0]    S_ch1_data_q           ;

    wire   [11:0]   S_P0_DATA_P            ;
    wire   [11:0]   S_P0_DATA_N            ;
    wire   [11:0]   S_P0_DATA_1_P          ;
    wire   [11:0]   S_P0_DATA_1_N          ;
    wire            S_RX_FRAME_P           ;
    wire            S_RX_FRAME_N           ;


    reg    [ 3:0]   S_RX_FRAME_P_DLY       ;
    reg    [ 3:0]   S_RX_FRAME_N_DLY       ;

    reg    [11:0]   S_P0_DATA_P_DLY        ;

    reg    [11:0]   S_P0_DATA_N_DLY        ;


    reg    [11:0]   S_P0_DATA_1_P_DLY      ;

    reg    [11:0]   S_P0_DATA_1_N_DLY      ;


    reg    [11:0]   S_P0_DATA_I            ;// synthesis MARK_DEBUG = true

    reg    [11:0]   S_P0_DATA_Q            ;// synthesis MARK_DEBUG = true

    reg    [ 3:0]   S_RX_FRAME             ;// synthesis MARK_DEBUG = true
    reg    [ 5:0]   S_RX_FRAME_6bit             ;// synthesis MARK_DEBUG = true
    wire   [ 5:0]   S_DATA_P               ;
    wire   [ 5:0]   S_DATA_N               ;

    reg             S_fifo_reset_dff1      ;
    reg             S_fifo_reset_dff2      ;
    reg    [31:0]   S_period_counter       ;
    reg             S_capture_en           ;// synthesis MARK_DEBUG = true
    reg             S_TXNRX_R_counter1_en           ;
    reg             S_TXNRX_R_counter2_en           ;
    reg             S_TXNRX_R_counter3_en           ;
    reg             S_TXNRX_R_counter4_en           ;
    reg             S_TXNRX_R_counter5_en           ;
    reg             S_TXNRX_R_counter6_en           ;
    reg             S_TXNRX_R_counter7_en           ;
    reg             S_TXNRX_R_counter8_en           ;
    reg             S_TXNRX_F_counter1_en           ;
    reg             S_TXNRX_F_counter2_en           ;
    reg             S_TXNRX_F_counter3_en           ;
    reg             S_TXNRX_F_counter4_en           ;
    reg             S_TXNRX_F_counter5_en           ;
    reg             S_TXNRX_F_counter6_en           ;
    reg             S_TXNRX_F_counter7_en           ;
    reg             S_TXNRX_F_counter8_en           ;

    reg             S_ENABLE_R_counter1_en           ;
    reg             S_ENABLE_R_counter2_en           ;
    reg             S_ENABLE_R_counter3_en           ;
    reg             S_ENABLE_R_counter4_en           ;
    reg             S_ENABLE_R_counter5_en           ;
    reg             S_ENABLE_R_counter6_en           ;
    reg             S_ENABLE_R_counter7_en           ;
    reg             S_ENABLE_R_counter8_en           ;
    reg             S_ENABLE_F_counter1_en           ;
    reg             S_ENABLE_F_counter2_en           ;
    reg             S_ENABLE_F_counter3_en           ;
    reg             S_ENABLE_F_counter4_en           ;
    reg             S_ENABLE_F_counter5_en           ;
    reg             S_ENABLE_F_counter6_en           ;
    reg             S_ENABLE_F_counter7_en           ;
    reg             S_ENABLE_F_counter8_en           ;

    always@(posedge I_bbp_clk) begin
        S_BBP_MODE           <=  I_BBP_MODE;
        S_adc_chan_sel       <=  I_adc_chan_sel;
        S_ensm_pin_control       <=  I_ensm_pin_control;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n) begin
            S_fifo_reset_dff1           <=  1'b0;
            S_fifo_reset_dff2           <=  1'b0;
        end
        else begin
            S_fifo_reset_dff1           <=  I_fifo_reset;
            S_fifo_reset_dff2           <=  S_fifo_reset_dff1;
        end
    end
    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_period_counter    <= 32'b0;
        else if(S_period_counter >= (I_period_counter - 32'b1))
            S_period_counter    <= 32'b0;
        else
            S_period_counter    <= S_period_counter + 1'b1;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_capture_en  <= 1'b0;
        else if(S_data_fifo_wr_rst_busy)
            S_capture_en  <= 1'b0;
        else if(~I_TDD_Control[1]) begin
            if((S_BBP_MODE == 4'b1001) && (S_adc_chan_sel == 2'b11) && (S_capture_en == 1'b0))
                S_capture_en  <= (S_RX_FRAME == 4'b1100) ? 1'b1 : 1'b0;//确保 LVDS TDD 2T2R时，FIFO一定是先写RX1
            else
                S_capture_en  <= 1'b1;
        end
        else if(!S_fifo_reset_dff2)
            S_capture_en  <= 1'b0;
        else if((S_period_counter == 32'b0) & (S_capture_en == 1'b0))
            S_capture_en  <= 1'b1;
        else
            S_capture_en  <= S_capture_en;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_R_counter1_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_R_counter1)
            S_TXNRX_R_counter1_en  <= 1'b1;
        else
            S_TXNRX_R_counter1_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_R_counter2_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_R_counter2)
            S_TXNRX_R_counter2_en  <= 1'b1;
        else
            S_TXNRX_R_counter2_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_R_counter3_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_R_counter3)
            S_TXNRX_R_counter3_en  <= 1'b1;
        else
            S_TXNRX_R_counter3_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_R_counter4_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_R_counter4)
            S_TXNRX_R_counter4_en  <= 1'b1;
        else
            S_TXNRX_R_counter4_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_R_counter5_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_R_counter5)
            S_TXNRX_R_counter5_en  <= 1'b1;
        else
            S_TXNRX_R_counter5_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_R_counter6_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_R_counter6)
            S_TXNRX_R_counter6_en  <= 1'b1;
        else
            S_TXNRX_R_counter6_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_R_counter7_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_R_counter7)
            S_TXNRX_R_counter7_en  <= 1'b1;
        else
            S_TXNRX_R_counter7_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_R_counter8_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_R_counter8)
            S_TXNRX_R_counter8_en  <= 1'b1;
        else
            S_TXNRX_R_counter8_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_F_counter1_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_F_counter1)
            S_TXNRX_F_counter1_en  <= 1'b1;
        else
            S_TXNRX_F_counter1_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_F_counter2_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_F_counter2)
            S_TXNRX_F_counter2_en  <= 1'b1;
        else
            S_TXNRX_F_counter2_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_F_counter3_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_F_counter3)
            S_TXNRX_F_counter3_en  <= 1'b1;
        else
            S_TXNRX_F_counter3_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_F_counter4_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_F_counter4)
            S_TXNRX_F_counter4_en  <= 1'b1;
        else
            S_TXNRX_F_counter4_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_F_counter5_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_F_counter5)
            S_TXNRX_F_counter5_en  <= 1'b1;
        else
            S_TXNRX_F_counter5_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_F_counter6_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_F_counter6)
            S_TXNRX_F_counter6_en  <= 1'b1;
        else
            S_TXNRX_F_counter6_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_F_counter7_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_F_counter7)
            S_TXNRX_F_counter7_en  <= 1'b1;
        else
            S_TXNRX_F_counter7_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_TXNRX_F_counter8_en  <= 1'b0;
        else if(S_period_counter == I_TXNRX_F_counter8)
            S_TXNRX_F_counter8_en  <= 1'b1;
        else
            S_TXNRX_F_counter8_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_R_counter1_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_R_counter1)
            S_ENABLE_R_counter1_en  <= 1'b1;
        else
            S_ENABLE_R_counter1_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_R_counter2_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_R_counter2)
            S_ENABLE_R_counter2_en  <= 1'b1;
        else
            S_ENABLE_R_counter2_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_R_counter3_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_R_counter3)
            S_ENABLE_R_counter3_en  <= 1'b1;
        else
            S_ENABLE_R_counter3_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_R_counter4_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_R_counter4)
            S_ENABLE_R_counter4_en  <= 1'b1;
        else
            S_ENABLE_R_counter4_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_R_counter5_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_R_counter5)
            S_ENABLE_R_counter5_en  <= 1'b1;
        else
            S_ENABLE_R_counter5_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_R_counter6_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_R_counter6)
            S_ENABLE_R_counter6_en  <= 1'b1;
        else
            S_ENABLE_R_counter6_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_R_counter7_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_R_counter7)
            S_ENABLE_R_counter7_en  <= 1'b1;
        else
            S_ENABLE_R_counter7_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_R_counter8_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_R_counter8)
            S_ENABLE_R_counter8_en  <= 1'b1;
        else
            S_ENABLE_R_counter8_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_F_counter1_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_F_counter1)
            S_ENABLE_F_counter1_en  <= 1'b1;
        else
            S_ENABLE_F_counter1_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_F_counter2_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_F_counter2)
            S_ENABLE_F_counter2_en  <= 1'b1;
        else
            S_ENABLE_F_counter2_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_F_counter3_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_F_counter3)
            S_ENABLE_F_counter3_en  <= 1'b1;
        else
            S_ENABLE_F_counter3_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_F_counter4_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_F_counter4)
            S_ENABLE_F_counter4_en  <= 1'b1;
        else
            S_ENABLE_F_counter4_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_F_counter5_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_F_counter5)
            S_ENABLE_F_counter5_en  <= 1'b1;
        else
            S_ENABLE_F_counter5_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_F_counter6_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_F_counter6)
            S_ENABLE_F_counter6_en  <= 1'b1;
        else
            S_ENABLE_F_counter6_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_F_counter7_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_F_counter7)
            S_ENABLE_F_counter7_en  <= 1'b1;
        else
            S_ENABLE_F_counter7_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_ENABLE_F_counter8_en  <= 1'b0;
        else if(S_period_counter == I_ENABLE_F_counter8)
            S_ENABLE_F_counter8_en  <= 1'b1;
        else
            S_ENABLE_F_counter8_en  <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            O_ensm_pin_control[0]    <= 1'b0;
        else if(~I_TDD_Control[1])
            O_ensm_pin_control[0]    <= 1'b0;
        else if( S_TXNRX_R_counter1_en | S_TXNRX_R_counter2_en | S_TXNRX_R_counter3_en | S_TXNRX_R_counter4_en | S_TXNRX_R_counter5_en | S_TXNRX_R_counter6_en | S_TXNRX_R_counter7_en | S_TXNRX_R_counter8_en)
            O_ensm_pin_control[0]    <= 1'b1;
        else if( S_TXNRX_F_counter1_en | S_TXNRX_F_counter2_en | S_TXNRX_F_counter3_en | S_TXNRX_F_counter4_en | S_TXNRX_F_counter5_en | S_TXNRX_F_counter6_en | S_TXNRX_F_counter7_en | S_TXNRX_F_counter8_en)
            O_ensm_pin_control[0]    <= 1'b0;
        else
            O_ensm_pin_control[0]    <= O_ensm_pin_control[0];
    end

    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            O_ensm_pin_control[1]    <= 1'b0;
        else if(~I_TDD_Control[1])
            O_ensm_pin_control[1]    <= 1'b0;
        else if( S_ENABLE_R_counter1_en | S_ENABLE_R_counter2_en | S_ENABLE_R_counter3_en | S_ENABLE_R_counter4_en | S_ENABLE_R_counter5_en | S_ENABLE_R_counter6_en | S_ENABLE_R_counter7_en | S_ENABLE_R_counter8_en)
            O_ensm_pin_control[1]    <= 1'b1;
        else if( S_ENABLE_F_counter1_en | S_ENABLE_F_counter2_en | S_ENABLE_F_counter3_en | S_ENABLE_F_counter4_en | S_ENABLE_F_counter5_en | S_ENABLE_F_counter6_en | S_ENABLE_F_counter7_en | S_ENABLE_F_counter8_en)
            O_ensm_pin_control[1]    <= 1'b0;
        else
            O_ensm_pin_control[1]    <= O_ensm_pin_control[1];
    end


    generate
        if((CMOS_LVDS == 0) || (CMOS_LVDS == 4)) begin : CMOS_0125A_BC
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA0 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[0]  ),
                     .Q1(S_P0_DATA_P[0]),
                     .Q2(S_P0_DATA_N[0])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA1 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[1]  ),
                     .Q1(S_P0_DATA_P[1]),
                     .Q2(S_P0_DATA_N[1])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA2 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[2]  ),
                     .Q1(S_P0_DATA_P[2]),
                     .Q2(S_P0_DATA_N[2])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA3 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[3]  ),
                     .Q1(S_P0_DATA_P[3]),
                     .Q2(S_P0_DATA_N[3])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA4 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[4]  ),
                     .Q1(S_P0_DATA_P[4]),
                     .Q2(S_P0_DATA_N[4])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA5 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[5]  ),
                     .Q1(S_P0_DATA_P[5]),
                     .Q2(S_P0_DATA_N[5])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA6 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[6]  ),
                     .Q1(S_P0_DATA_P[6]),
                     .Q2(S_P0_DATA_N[6])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA7 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[7]  ),
                     .Q1(S_P0_DATA_P[7]),
                     .Q2(S_P0_DATA_N[7])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA8 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[8]  ),
                     .Q1(S_P0_DATA_P[8]),
                     .Q2(S_P0_DATA_N[8])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA9 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[9]  ),
                     .Q1(S_P0_DATA_P[9]),
                     .Q2(S_P0_DATA_N[9])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA10 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[10] ),
                     .Q1(S_P0_DATA_P[10]),
                     .Q2(S_P0_DATA_N[10])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA11 (
                     .CE(1'b1           ),
                     .R (1'b0           ),
                     .S (1'b0           ),
                     .C (I_bbp_clk      ),
                     .D (I_P0_DATA[11]  ),
                     .Q1(S_P0_DATA_P[11]),
                     .Q2(S_P0_DATA_N[11])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_RX_FRAME (
                     .CE(1'b1           ),
                     .R (1'b0           ),
                     .S (1'b0           ),
                     .C (I_bbp_clk      ),
                     .D (I_RX_FRAME     ),
                     .Q1(S_RX_FRAME_P   ),
                     .Q2(S_RX_FRAME_N   )
                 );
        end
        else if(CMOS_LVDS == 1) begin : CMOS_67
            //=========================================================
            //=========================================================
            reg    [11:0]    S_R_P0_DATA_P   ;
            reg    [11:0]    S_R_P0_DATA_N   ;
            reg    [11:0]    S_R_P0_DATA_1_P ;
            reg    [11:0]    S_R_P0_DATA_1_N ;
            reg              S_R_RX_FRAME_P  ;
            reg              S_R_RX_FRAME_N  ;
            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n) begin
                    S_R_P0_DATA_P    <= 12'b0;
                    S_R_P0_DATA_1_P  <= 12'b0;
                    S_R_RX_FRAME_P   <= 1'b0;

                end
                else begin
                    S_R_P0_DATA_P    <= I_P0_DATA;
                    S_R_P0_DATA_1_P  <= I_P0_DATA_1;
                    S_R_RX_FRAME_P   <= I_RX_FRAME;
                end
            end
            always@(negedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n) begin
                    S_R_P0_DATA_N    <= 12'b0;
                    S_R_P0_DATA_1_N  <= 12'b0;
                    S_R_RX_FRAME_N   <= 1'b0;

                end
                else begin
                    S_R_P0_DATA_N    <= I_P0_DATA;
                    S_R_P0_DATA_1_N  <= I_P0_DATA_1;
                    S_R_RX_FRAME_N   <= I_RX_FRAME;
                end
            end

            assign   S_P0_DATA_P      =  S_R_P0_DATA_P  ;
            assign   S_P0_DATA_N      =  S_R_P0_DATA_N  ;
            assign   S_P0_DATA_1_P    =  S_R_P0_DATA_1_P;
            assign   S_P0_DATA_1_N    =  S_R_P0_DATA_1_N;
            assign   S_RX_FRAME_P     =  S_R_RX_FRAME_P ;
            assign   S_RX_FRAME_N     =  S_R_RX_FRAME_N ;
            //=========================================================
            //=========================================================
        end
        else// if(CMOS_LVDS == 2)
        begin : LVDS_3489

`ifdef ANLOGIC_DR1

            DR1_LOGIC_IDDR #(
                               .ASYNCRST("ENABLE"),
                               .PIPEMODE("PIPED")
                           ) IDDR_DATA0 (
                               .q0 (S_P0_DATA_P[0]),
                               .q1 (S_P0_DATA_N[0]),
                               .clk(I_bbp_clk     ),
                               .d  (I_P0_DATA[0]  ),
                               .rst(~I_reset_n          )
                           );

            DR1_LOGIC_IDDR #(
                               .ASYNCRST("ENABLE"),
                               .PIPEMODE("PIPED")
                           ) IDDR_DATA1 (
                               .q0 (S_P0_DATA_P[1]),
                               .q1 (S_P0_DATA_N[1]),
                               .clk(I_bbp_clk     ),
                               .d  (I_P0_DATA[1]  ),
                               .rst(~I_reset_n          )
                           );

            DR1_LOGIC_IDDR #(
                               .ASYNCRST("ENABLE"),
                               .PIPEMODE("PIPED")
                           ) IDDR_DATA2 (
                               .q0 (S_P0_DATA_P[2]),
                               .q1 (S_P0_DATA_N[2]),
                               .clk(I_bbp_clk     ),
                               .d  (I_P0_DATA[2]  ),
                               .rst(~I_reset_n           )
                           );

            DR1_LOGIC_IDDR #(
                               .ASYNCRST("ENABLE"),
                               .PIPEMODE("PIPED")
                           ) IDDR_DATA3 (
                               .q0 (S_P0_DATA_P[3]),
                               .q1 (S_P0_DATA_N[3]),
                               .clk(I_bbp_clk     ),
                               .d  (I_P0_DATA[3]  ),
                               .rst(~I_reset_n          )
                           );

            DR1_LOGIC_IDDR #(
                               .ASYNCRST("ENABLE"),
                               .PIPEMODE("PIPED")
                           ) IDDR_DATA4 (
                               .q0 (S_P0_DATA_P[4]),
                               .q1 (S_P0_DATA_N[4]),
                               .clk(I_bbp_clk     ),
                               .d  (I_P0_DATA[4]  ),
                               .rst(~I_reset_n         )
                           );

            DR1_LOGIC_IDDR #(
                               .ASYNCRST("ENABLE"),
                               .PIPEMODE("PIPED")
                           ) IDDR_DATA5 (
                               .q0 (S_P0_DATA_P[5]),
                               .q1 (S_P0_DATA_N[5]),
                               .clk(I_bbp_clk     ),
                               .d  (I_P0_DATA[5]  ),
                               .rst(~I_reset_n    )
                           );

               DR1_LOGIC_IDDR #(
                   .ASYNCRST("ENABLE"),
                   .PIPEMODE("PIPED")
               ) IDDR_DATA6 (
                   .q0 (S_P0_DATA_P[6]),
                   .q1 (S_P0_DATA_N[6]),
                   .clk(I_bbp_clk     ),
                   .d  (I_P0_DATA[6]  ),
                   .rst(~I_reset_n    )
               );

               DR1_LOGIC_IDDR #(
                   .ASYNCRST("ENABLE"),
                   .PIPEMODE("PIPED")
               ) IDDR_DATA7 (
                   .q0 (S_P0_DATA_P[7]),
                   .q1 (S_P0_DATA_N[7]),
                   .clk(I_bbp_clk     ),
                   .d  (I_P0_DATA[7]  ),
                   .rst(~I_reset_n    )
               );

               DR1_LOGIC_IDDR #(
                   .ASYNCRST("ENABLE"),
                   .PIPEMODE("PIPED")
               ) IDDR_DATA8 (
                   .q0 (S_P0_DATA_P[8]),
                   .q1 (S_P0_DATA_N[8]),
                   .clk(I_bbp_clk     ),
                   .d  (I_P0_DATA[8]  ),
                   .rst(~I_reset_n    )
               );

               DR1_LOGIC_IDDR #(
                   .ASYNCRST("ENABLE"),
                   .PIPEMODE("PIPED")
               ) IDDR_DATA9 (
                   .q0 (S_P0_DATA_P[9]),
                   .q1 (S_P0_DATA_N[9]),
                   .clk(I_bbp_clk     ),
                   .d  (I_P0_DATA[9]  ),
                   .rst(~I_reset_n    )
               );

               DR1_LOGIC_IDDR #(
                   .ASYNCRST("ENABLE"),
                   .PIPEMODE("PIPED")
               ) IDDR_DATA10 (
                   .q0 (S_P0_DATA_P[10]),
                   .q1 (S_P0_DATA_N[10]),
                   .clk(I_bbp_clk      ),
                   .d  (I_P0_DATA[10]  ),
                   .rst(~I_reset_n     )
               );

               DR1_LOGIC_IDDR #(
                   .ASYNCRST("ENABLE"),
                   .PIPEMODE("PIPED")
               ) IDDR_DATA11 (
                   .q0 (S_P0_DATA_P[11]),
                   .q1 (S_P0_DATA_N[11]),
                   .clk(I_bbp_clk      ),
                   .d  (I_P0_DATA[11]  ),
                   .rst(~I_reset_n     )
               );

            // RX_FRAME DDR采样
            DR1_LOGIC_IDDR #(
                               .ASYNCRST("ENABLE"),
                               .PIPEMODE("PIPED")
                           ) IDDR_RX_FRAME (
                               .q0 (S_RX_FRAME_P),
                               .q1 (S_RX_FRAME_N),
                               .clk(I_bbp_clk   ),
                               .d  (I_RX_FRAME  ),
                               .rst(~I_reset_n  )
                           );
`else
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA0 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[0]  ),
                     .Q1(S_P0_DATA_P[0]),
                     .Q2(S_P0_DATA_N[0])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA1 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[1]  ),
                     .Q1(S_P0_DATA_P[1]),
                     .Q2(S_P0_DATA_N[1])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA2 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[2]  ),
                     .Q1(S_P0_DATA_P[2]),
                     .Q2(S_P0_DATA_N[2])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA3 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[3]  ),
                     .Q1(S_P0_DATA_P[3]),
                     .Q2(S_P0_DATA_N[3])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA4 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[4]  ),
                     .Q1(S_P0_DATA_P[4]),
                     .Q2(S_P0_DATA_N[4])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA5 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[5]  ),
                     .Q1(S_P0_DATA_P[5]),
                     .Q2(S_P0_DATA_N[5])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA6 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[6]  ),
                     .Q1(S_P0_DATA_P[6]),
                     .Q2(S_P0_DATA_N[6])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA7 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[7]  ),
                     .Q1(S_P0_DATA_P[7]),
                     .Q2(S_P0_DATA_N[7])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA8 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[8]  ),
                     .Q1(S_P0_DATA_P[8]),
                     .Q2(S_P0_DATA_N[8])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA9 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[9]  ),
                     .Q1(S_P0_DATA_P[9]),
                     .Q2(S_P0_DATA_N[9])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA10 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[10] ),
                     .Q1(S_P0_DATA_P[10]),
                     .Q2(S_P0_DATA_N[10])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_DATA11 (
                     .CE(1'b1          ),
                     .R (1'b0          ),
                     .S (1'b0          ),
                     .C (I_bbp_clk     ),
                     .D (I_P0_DATA[11] ),
                     .Q1(S_P0_DATA_P[11]),
                     .Q2(S_P0_DATA_N[11])
                 );
            IDDR #(.DDR_CLK_EDGE ("SAME_EDGE_PIPELINED")) IDDR_RX_FRAME (
                     .CE(1'b1           ),
                     .R (1'b0           ),
                     .S (1'b0           ),
                     .C (I_bbp_clk      ),
                     .D (I_RX_FRAME     ),
                     .Q1(S_RX_FRAME_P   ),
                     .Q2(S_RX_FRAME_N   )
                 );

`endif
        end
    endgenerate


    assign   S_DATA_P = swap_port_sel ? {S_P0_DATA_P[5],S_P0_DATA_P[4],S_P0_DATA_P[3],S_P0_DATA_P[2],S_P0_DATA_P[1],S_P0_DATA_P[0]} : {S_P0_DATA_P[11],S_P0_DATA_P[10],S_P0_DATA_P[9],S_P0_DATA_P[8],S_P0_DATA_P[7],S_P0_DATA_P[6]};
    assign   S_DATA_N = swap_port_sel ? {S_P0_DATA_N[5],S_P0_DATA_N[4],S_P0_DATA_N[3],S_P0_DATA_N[2],S_P0_DATA_N[1],S_P0_DATA_N[0]} : {S_P0_DATA_N[11],S_P0_DATA_N[10],S_P0_DATA_N[9],S_P0_DATA_N[8],S_P0_DATA_N[7],S_P0_DATA_N[6]};
    always@(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n) begin
            S_RX_FRAME_P_DLY    <= 4'b0;
            S_RX_FRAME_N_DLY    <= 4'b0;
            S_P0_DATA_P_DLY     <= 12'b0;
            S_P0_DATA_N_DLY     <= 12'b0;

            S_P0_DATA_1_P_DLY   <= 12'b0;
            S_P0_DATA_1_N_DLY   <= 12'b0;

            S_P0_DATA_I         <= 12'b0;
            S_P0_DATA_Q         <= 12'b0;
            S_RX_FRAME          <= 4'b0 ;
            S_RX_FRAME_6bit          <= 6'b0 ;
        end
        else begin
            S_RX_FRAME_P_DLY   <= {S_RX_FRAME_P_DLY[2:0],S_RX_FRAME_P};
            S_RX_FRAME_N_DLY   <= {S_RX_FRAME_N_DLY[2:0],S_RX_FRAME_N};
            S_P0_DATA_P_DLY    <= S_P0_DATA_P;
            S_P0_DATA_N_DLY    <= S_P0_DATA_N;

            S_P0_DATA_1_P_DLY  <= S_P0_DATA_1_P;
            S_P0_DATA_1_N_DLY  <= S_P0_DATA_1_N;

            S_P0_DATA_I        <= {S_P0_DATA_I[5:0],S_DATA_P};
            S_P0_DATA_Q        <= {S_P0_DATA_Q[5:0],S_DATA_N};
            S_RX_FRAME         <= {S_RX_FRAME[1:0],S_RX_FRAME_P,S_RX_FRAME_N};
            S_RX_FRAME_6bit         <= {S_RX_FRAME_6bit[3:0],S_RX_FRAME_P,S_RX_FRAME_N};
        end
    end


    generate
        if((CMOS_LVDS == 0) || (CMOS_LVDS == 4)) begin : CMOS_0125A_BC_1
            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n)
                    S_fifo_write_data_i[15:0] <= 16'b0;
                else if((S_RX_FRAME_P_DLY[0] == 1'b1) & ((S_BBP_MODE == 4'b000) | (S_BBP_MODE == 4'b001)))
                    S_fifo_write_data_i[15:0] <= {3'b0,S_RX_FRAME_P_DLY[0],S_P0_DATA_P_DLY};
                else if((S_RX_FRAME_P_DLY == 4'b1001) & (S_BBP_MODE == 4'b010) & S_adc_chan_sel[0])
                    S_fifo_write_data_i[15:0] <= {3'b0,S_RX_FRAME_P_DLY[0],S_P0_DATA_P_DLY};
                else if((S_RX_FRAME_P_DLY == 4'b0110) & (S_BBP_MODE == 4'b010) & S_adc_chan_sel[1])
                    S_fifo_write_data_i[15:0] <= {3'b0,S_RX_FRAME_P_DLY[1],S_P0_DATA_P_DLY};
                else if((S_BBP_MODE == 4'b101) | (S_BBP_MODE == 4'b1011))
                    S_fifo_write_data_i[15:0] <= {3'b0,1'b1,S_P0_DATA_P_DLY};
                else if((S_RX_FRAME == 4'b0011) & ((S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1100)) & S_adc_chan_sel[0])
                    S_fifo_write_data_i[15:0] <= {3'b0,1'b1,S_P0_DATA_P_DLY};
                else if((S_RX_FRAME == 4'b1100) & ((S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1100)) & S_adc_chan_sel[1])
                    S_fifo_write_data_i[15:0] <= {3'b0,1'b1,S_P0_DATA_P_DLY};
                else
                    S_fifo_write_data_i[15:0] <= S_fifo_write_data_i[15:0];
            end
            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n)
                    S_fifo_write_data_q[15:0] <= 16'b0;
                else if((S_RX_FRAME_P_DLY[0] == 1'b0) & ((S_BBP_MODE == 4'b000) | (S_BBP_MODE == 4'b001)))
                    S_fifo_write_data_q[15:0] <= {3'b0,S_RX_FRAME_P_DLY[0],S_P0_DATA_P_DLY};
                else if((S_RX_FRAME_P_DLY == 4'b0011) & (S_BBP_MODE == 4'b010) & S_adc_chan_sel[0])
                    S_fifo_write_data_q[15:0] <= {3'b0,S_RX_FRAME_P_DLY[2],S_P0_DATA_P_DLY};
                else if((S_RX_FRAME_P_DLY == 4'b1100) & (S_BBP_MODE == 4'b010) & S_adc_chan_sel[1])
                    S_fifo_write_data_q[15:0] <= {3'b1,S_RX_FRAME_P_DLY[0],S_P0_DATA_P_DLY};
                else if((S_BBP_MODE == 4'b101) | (S_BBP_MODE == 4'b1011))
                    S_fifo_write_data_q[15:0] <= {3'b0,1'b0,S_P0_DATA_N_DLY};
                else if((S_RX_FRAME == 4'b0011) & ((S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1100)) & S_adc_chan_sel[0])
                    S_fifo_write_data_q[15:0] <= {3'b0,1'b0,S_P0_DATA_N_DLY};
                else if((S_RX_FRAME == 4'b1100) & ((S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1100)) & S_adc_chan_sel[1])
                    S_fifo_write_data_q[15:0] <= {3'b1,1'b0,S_P0_DATA_N_DLY};
                else
                    S_fifo_write_data_q[15:0] <= S_fifo_write_data_q[15:0];
            end
            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n)
                    S_fifo_write_en <= 1'b0;
                else if((S_RX_FRAME_P_DLY[0] == 1'b0) & ((S_BBP_MODE == 4'b000) | (S_BBP_MODE == 4'b001)))
                    S_fifo_write_en <= 1'b1;
                else if((S_RX_FRAME_P_DLY == 4'b0011) & (S_BBP_MODE == 4'b010) & S_adc_chan_sel[0])
                    S_fifo_write_en <= 1'b1;
                else if((S_RX_FRAME_P_DLY == 4'b1100) & (S_BBP_MODE == 4'b010) & S_adc_chan_sel[1])
                    S_fifo_write_en <= 1'b1;
                else if((S_RX_FRAME[1:0] == 2'b10) & ((S_BBP_MODE == 4'b101) | (S_BBP_MODE == 4'b1011)))
                    S_fifo_write_en <= 1'b1;
                else if((S_RX_FRAME == 4'b0011) & ((S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1100)) & S_adc_chan_sel[0])
                    S_fifo_write_en <= 1'b1;
                else if((S_RX_FRAME == 4'b1100) & ((S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1100)) & S_adc_chan_sel[1])
                    S_fifo_write_en <= 1'b1;
                else
                    S_fifo_write_en <= 1'b0;
            end

            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n)
                    S_fifo0_write_en <= 1'b0;
                else if((S_RX_FRAME_P_DLY[0] == 1'b0) & ((S_BBP_MODE == 4'b000) | (S_BBP_MODE == 4'b001)))
                    S_fifo0_write_en <= 1'b1;
                else if((S_RX_FRAME_P_DLY == 4'b0011) & (S_BBP_MODE == 4'b010) & S_adc_chan_sel[0])
                    S_fifo0_write_en <= 1'b1;
                else if((S_RX_FRAME[1:0] == 2'b10) & ((S_BBP_MODE == 4'b101) | (S_BBP_MODE == 4'b1011)))
                    S_fifo0_write_en <= 1'b1;
                else if((S_RX_FRAME == 4'b0011) & ((S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1100)) & S_adc_chan_sel[0])
                    S_fifo0_write_en <= 1'b1;
                else
                    S_fifo0_write_en <= 1'b0;
            end
            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n)
                    S_fifo1_write_en <= 1'b0;
                else if((S_RX_FRAME_P_DLY == 4'b1100) & (S_BBP_MODE == 4'b010) & S_adc_chan_sel[1])
                    S_fifo1_write_en <= 1'b1;
                else if((S_RX_FRAME == 4'b1100) & ((S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1100)) & S_adc_chan_sel[1])
                    S_fifo1_write_en <= 1'b1;
                else
                    S_fifo1_write_en <= 1'b0;
            end
            assign  S_fifo0_write_data_i    = S_fifo_write_data_i ;
            assign  S_fifo0_write_data_q    = S_fifo_write_data_q ;
            assign  S_fifo1_write_data_i    = S_fifo_write_data_i ;
            assign  S_fifo1_write_data_q    = S_fifo_write_data_q ;

        end
        else if(CMOS_LVDS == 1) begin : CMOS_67_1
            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n) begin
                    S_fifo_write_data_i[15:0]  <= 16'b0;
                    S_fifo_write_data_ii[15:0] <= 16'b0;
                end
                else if(S_BBP_MODE == 4'b110) begin
                    S_fifo_write_data_i[15:0]  <= S_adc_chan_sel[0] ? {4'b1,S_P0_DATA_P_DLY} : 16'b0;
                    S_fifo_write_data_ii[15:0] <= S_adc_chan_sel[1] ? {4'b1,S_P0_DATA_N_DLY} : 16'b0;
                end
                else if(S_BBP_MODE == 4'b111) begin
                    S_fifo_write_data_i[15:0]  <= {4'b1,S_P0_DATA_P_DLY};
                    S_fifo_write_data_ii[15:0] <= 16'b0;
                end
                else begin
                    S_fifo_write_data_i[15:0]  <= S_fifo_write_data_i[15:0];
                    S_fifo_write_data_ii[15:0] <= 16'b0;
                end
            end
            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n) begin
                    S_fifo_write_data_q[15:0]  <= 16'b0;
                    S_fifo_write_data_qq[15:0] <= 16'b0;
                end
                else if(S_BBP_MODE == 4'b110) begin
                    S_fifo_write_data_q[15:0]  <= S_adc_chan_sel[0] ? {4'b0,S_P0_DATA_1_P_DLY} : 16'b0;
                    S_fifo_write_data_qq[15:0] <= S_adc_chan_sel[1] ? {4'h2,S_P0_DATA_1_N_DLY} : 16'b0;
                end
                else if(S_BBP_MODE == 4'b111) begin
                    S_fifo_write_data_q[15:0]  <= {4'b0,S_P0_DATA_1_P_DLY};
                    S_fifo_write_data_qq[15:0] <= 16'b0;
                end
                else begin
                    S_fifo_write_data_q[15:0]  <= S_fifo_write_data_q[15:0];
                    S_fifo_write_data_qq[15:0] <= 16'b0;
                end
            end
            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n)
                    S_fifo_write_en <= 1'b0;
                else if((S_BBP_MODE == 4'b110) | (S_BBP_MODE == 4'b111))
                    S_fifo_write_en <= 1'b1;
                else
                    S_fifo_write_en <= 1'b0;
            end

            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n)
                    S_fifo0_write_en <= 1'b0;
                else if((S_BBP_MODE == 4'b110) | (S_BBP_MODE == 4'b111))
                    S_fifo0_write_en <= 1'b1;
                else
                    S_fifo0_write_en <= 1'b0;
            end
            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n)
                    S_fifo1_write_en <= 1'b0;
                else if(S_BBP_MODE == 4'b110)
                    S_fifo1_write_en <= 1'b1;
                else
                    S_fifo1_write_en <= 1'b0;
            end
            assign  S_fifo0_write_data_i    = S_fifo_write_data_i ;
            assign  S_fifo0_write_data_q    = S_fifo_write_data_q ;
            assign  S_fifo1_write_data_i    = S_fifo_write_data_ii ;
            assign  S_fifo1_write_data_q    = S_fifo_write_data_qq ;

        end
        else// if(CMOS_LVDS == 2)
        begin : LVDS_3489_1
            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n) begin
                    S_fifo_write_data_i[15:0] <= 16'b0;
                    S_fifo_write_data_q[15:0] <= 16'b0;
                end
                else begin
                    case(S_BBP_MODE)
                        4'b0011:
                            if(S_RX_FRAME == 4'b1100) begin
                                S_fifo_write_data_i[15:0] <= {4'b1,S_P0_DATA_I};
                                S_fifo_write_data_q[15:0] <= {4'b0,S_P0_DATA_Q};
                            end
                        4'b0100:
                            if((S_RX_FRAME == 4'b1111) & S_adc_chan_sel[0]) begin
                                S_fifo_write_data_i[15:0] <= {4'b1,S_P0_DATA_I};
                                S_fifo_write_data_q[15:0] <= {4'b0,S_P0_DATA_Q};
                            end
                            else if((S_RX_FRAME == 4'b0000) & S_adc_chan_sel[1]) begin
                                S_fifo_write_data_i[15:0] <= {4'b1,S_P0_DATA_I};
                                S_fifo_write_data_q[15:0] <= {4'h2,S_P0_DATA_Q};
                            end
                        4'b1000:
                            if(S_RX_FRAME[1:0] == 2'b10) begin
                                S_fifo_write_data_i[15:0] <= {4'b1,S_P0_DATA_P_DLY};
                                S_fifo_write_data_q[15:0] <= {4'b0,S_P0_DATA_N_DLY};
                            end
                        4'b1001:
                            if((S_RX_FRAME == 4'b0011) & S_adc_chan_sel[0]) begin
                                S_fifo_write_data_i[15:0] <= {4'b1,S_P0_DATA_P_DLY};
                                S_fifo_write_data_q[15:0] <= {4'h0,S_P0_DATA_N_DLY};
                            end
                            else if((S_RX_FRAME == 4'b1100) & S_adc_chan_sel[1]) begin
                                S_fifo_write_data_i[15:0] <= {4'b1,S_P0_DATA_P_DLY};
                                S_fifo_write_data_q[15:0] <= {4'h2,S_P0_DATA_N_DLY};//bit13,channel indication
                            end
                        default:
                            ;
                    endcase
                end
            end
            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n) begin
                    S_fifo0_write_en <= 1'b0;
                    S_fifo1_write_en <= 1'b0;
                end
                else if(S_capture_en)
                case(S_BBP_MODE)
                    4'b0011: begin
                        if(S_RX_FRAME == 4'b1100) begin
                            S_fifo0_write_en <= 1'b1;
                            S_fifo1_write_en <= 1'b0;
                        end
                        else begin
                            S_fifo0_write_en <= 1'b0;
                            S_fifo1_write_en <= 1'b0;
                        end
                    end
                    4'b0100: begin
                        if((S_RX_FRAME_6bit == 6'b001111) & S_adc_chan_sel[0]) begin
                            S_fifo0_write_en <= 1'b1;
                            S_fifo1_write_en <= 1'b0;
                        end
                        else if((S_RX_FRAME_6bit == 6'b110000) & S_adc_chan_sel[1]) begin
                            S_fifo0_write_en <= 1'b0;
                            S_fifo1_write_en <= 1'b1;
                        end
                        else begin
                            S_fifo0_write_en <= 1'b0;
                            S_fifo1_write_en <= 1'b0;
                        end
                    end
                    4'b1000: begin
                        if(((S_RX_FRAME[1:0] == 2'b00) || (S_RX_FRAME[1:0] == 2'b10))) begin
                            S_fifo0_write_en <= 1'b1;
                            S_fifo1_write_en <= 1'b0;
                        end
                        else begin
                            S_fifo0_write_en <= 1'b0;
                            S_fifo1_write_en <= 1'b0;
                        end
                    end
                    4'b1001: begin
                        if(S_RX_FRAME == 4'b0000) begin
                            if(S_adc_chan_sel[0])
                                S_fifo0_write_en <= ~S_fifo0_write_en;
                            else
                                S_fifo0_write_en <= 1'b0;
                            if(S_adc_chan_sel[1])
                                S_fifo1_write_en <= ~S_fifo1_write_en;
                            else
                                S_fifo1_write_en <= 1'b0;
                        end
                        else if((S_RX_FRAME == 4'b0011) & S_adc_chan_sel[0]) begin
                            S_fifo0_write_en <= 1'b1;
                            S_fifo1_write_en <= 1'b0;
                        end
                        else if((S_RX_FRAME == 4'b1100) & S_adc_chan_sel[1]) begin
                            S_fifo0_write_en <= 1'b0;
                            S_fifo1_write_en <= 1'b1;
                        end
                        else begin
                            S_fifo0_write_en <= 1'b0;
                            S_fifo1_write_en <= 1'b0;
                        end
                    end
                    default: begin
                        S_fifo0_write_en <= 1'b0;
                        S_fifo1_write_en <= 1'b0;
                    end
                endcase
                else begin
                    S_fifo0_write_en <= 1'b0;
                    S_fifo1_write_en <= 1'b0;
                end
            end

            always@(posedge I_bbp_clk or negedge I_reset_n) begin
                if(!I_reset_n)
                    S_fifo_write_en <= 1'b0;
                else if(S_capture_en)
                case(S_BBP_MODE)
                    4'b0011:
                        if(S_RX_FRAME == 4'b1100)
                            S_fifo_write_en <= 1'b1;
                        else
                            S_fifo_write_en <= 1'b0;
                    4'b0100:
                        if((S_RX_FRAME_6bit == 6'b001111) & S_adc_chan_sel[0])
                            S_fifo_write_en <= 1'b1;
                        else if((S_RX_FRAME_6bit == 6'b110000) & S_adc_chan_sel[1])
                            S_fifo_write_en <= 1'b1;
                        else
                            S_fifo_write_en <= 1'b0;
                    4'b1000:
                        if((S_RX_FRAME[1:0] == 2'b00) || (S_RX_FRAME[1:0] == 2'b10))
                            S_fifo_write_en <= 1'b1;
                        else
                            S_fifo_write_en <= 1'b0;
                    4'b1001:
                        if(S_RX_FRAME == 4'b0000)
                            if((S_adc_chan_sel[1:0] == 2'b01) || (S_adc_chan_sel[1:0] == 2'b10))
                                S_fifo_write_en <= ~S_fifo_write_en;
                            else if(S_adc_chan_sel[1:0] == 2'b11)
                                S_fifo_write_en <= 1'b1;
                            else
                                S_fifo_write_en <= 1'b0;
                        else if((S_RX_FRAME == 4'b0011) & S_adc_chan_sel[0])
                            S_fifo_write_en <= 1'b1;
                        else if((S_RX_FRAME == 4'b1100) & S_adc_chan_sel[1])
                            S_fifo_write_en <= 1'b1;
                        else
                            S_fifo_write_en <= 1'b0;
                    default:
                        S_fifo_write_en <= 1'b0;
                endcase
                else
                    S_fifo_write_en <= 1'b0;
            end

            assign  S_fifo0_write_data_i    = S_fifo_write_data_i ;
            assign  S_fifo0_write_data_q    = S_fifo_write_data_q ;
            assign  S_fifo1_write_data_i    = S_fifo_write_data_i ;
            assign  S_fifo1_write_data_q    = S_fifo_write_data_q ;
        end
    endgenerate

    always@(posedge I_bbp_clk) begin
        S_fifo0_write_en_dff0 <= S_fifo0_write_en;
        S_fifo1_write_en_dff0 <= S_fifo1_write_en;
        S_fifo_write_en_tmp <= S_fifo0_write_en_dff0 | S_fifo1_write_en_dff0 ;
    end

    always@(posedge I_bbp_clk) begin
        if(S_fifo0_write_en) begin
            S_fifo0_write_data_i_dff0 <= S_fifo0_write_data_i;
            S_fifo0_write_data_q_dff0 <= S_fifo0_write_data_q;
            S_fifo0_write_data_i_dff1 <= S_fifo0_write_data_i_dff0;
            S_fifo0_write_data_q_dff1 <= S_fifo0_write_data_q_dff0;
            S_fifo0_write_data_i_dff2 <= S_fifo0_write_data_i_dff1;
            S_fifo0_write_data_q_dff2 <= S_fifo0_write_data_q_dff1;
            S_fifo0_write_data_i_dff3 <= S_fifo0_write_data_i_dff2;
            S_fifo0_write_data_q_dff3 <= S_fifo0_write_data_q_dff2;
            S_fifo0_write_data_i_dff4 <= S_fifo0_write_data_i_dff3;
            S_fifo0_write_data_q_dff4 <= S_fifo0_write_data_q_dff3;
            S_fifo0_write_data_i_dff5 <= S_fifo0_write_data_i_dff4;
            S_fifo0_write_data_q_dff5 <= S_fifo0_write_data_q_dff4;
            S_fifo0_write_data_i_dff6 <= S_fifo0_write_data_i_dff5;
            S_fifo0_write_data_q_dff6 <= S_fifo0_write_data_q_dff5;
            S_fifo0_write_data_i_dff7 <= S_fifo0_write_data_i_dff6;
            S_fifo0_write_data_q_dff7 <= S_fifo0_write_data_q_dff6;
        end
    end

    always@(posedge I_bbp_clk) begin
        if(S_fifo1_write_en) begin
            S_fifo1_write_data_i_dff0 <= S_fifo1_write_data_i;
            S_fifo1_write_data_q_dff0 <= S_fifo1_write_data_q;
            S_fifo1_write_data_i_dff1 <= S_fifo1_write_data_i_dff0;
            S_fifo1_write_data_q_dff1 <= S_fifo1_write_data_q_dff0;
            S_fifo1_write_data_i_dff2 <= S_fifo1_write_data_i_dff1;
            S_fifo1_write_data_q_dff2 <= S_fifo1_write_data_q_dff1;
            S_fifo1_write_data_i_dff3 <= S_fifo1_write_data_i_dff2;
            S_fifo1_write_data_q_dff3 <= S_fifo1_write_data_q_dff2;
            S_fifo1_write_data_i_dff4 <= S_fifo1_write_data_i_dff3;
            S_fifo1_write_data_q_dff4 <= S_fifo1_write_data_q_dff3;
            S_fifo1_write_data_i_dff5 <= S_fifo1_write_data_i_dff4;
            S_fifo1_write_data_q_dff5 <= S_fifo1_write_data_q_dff4;
            S_fifo1_write_data_i_dff6 <= S_fifo1_write_data_i_dff5;
            S_fifo1_write_data_q_dff6 <= S_fifo1_write_data_q_dff5;
            S_fifo1_write_data_i_dff7 <= S_fifo1_write_data_i_dff6;
            S_fifo1_write_data_q_dff7 <= S_fifo1_write_data_q_dff6;
        end
    end

    always@(posedge I_bbp_clk) begin
        r_RX1_DATA_SEL <= RX1_DATA_SEL ;
        r_RX2_DATA_SEL <= RX2_DATA_SEL ;
    end

    always@(posedge I_bbp_clk) begin
        if(S_fifo0_write_en_dff0) begin
            S_fifo_write_data_i_tmp <= S_fifo0_write_data_i_dff0;
            S_fifo_write_data_q_tmp <= S_fifo0_write_data_q_dff0;
            //case(r_RX1_DATA_SEL)
            //3'd0:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo0_write_data_i_dff0;
            //        S_fifo_write_data_q_tmp <= S_fifo0_write_data_q_dff0;
            //    end
            //3'd1:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo0_write_data_i_dff1;
            //        S_fifo_write_data_q_tmp <= S_fifo0_write_data_q_dff1;
            //    end
            //3'd2:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo0_write_data_i_dff2;
            //        S_fifo_write_data_q_tmp <= S_fifo0_write_data_q_dff2;
            //    end
            //3'd3:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo0_write_data_i_dff3;
            //        S_fifo_write_data_q_tmp <= S_fifo0_write_data_q_dff3;
            //    end
            //3'd4:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo0_write_data_i_dff4;
            //        S_fifo_write_data_q_tmp <= S_fifo0_write_data_q_dff4;
            //    end
            //3'd5:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo0_write_data_i_dff5;
            //        S_fifo_write_data_q_tmp <= S_fifo0_write_data_q_dff5;
            //    end
            //3'd6:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo0_write_data_i_dff6;
            //        S_fifo_write_data_q_tmp <= S_fifo0_write_data_q_dff6;
            //    end
            //3'd7:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo0_write_data_i_dff7;
            //        S_fifo_write_data_q_tmp <= S_fifo0_write_data_q_dff7;
            //    end
            //default:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo0_write_data_i_dff3;
            //        S_fifo_write_data_q_tmp <= S_fifo0_write_data_q_dff3;
            //    end
            //endcase
        end
        else if(S_fifo1_write_en_dff0) begin
            S_fifo_write_data_i_tmp <= S_fifo1_write_data_i_dff0;
            S_fifo_write_data_q_tmp <= S_fifo1_write_data_q_dff0;
            //case(r_RX2_DATA_SEL)
            //3'd0:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo1_write_data_i_dff0;
            //        S_fifo_write_data_q_tmp <= S_fifo1_write_data_q_dff0;
            //    end
            //3'd1:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo1_write_data_i_dff1;
            //        S_fifo_write_data_q_tmp <= S_fifo1_write_data_q_dff1;
            //    end
            //3'd2:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo1_write_data_i_dff2;
            //        S_fifo_write_data_q_tmp <= S_fifo1_write_data_q_dff2;
            //    end
            //3'd3:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo1_write_data_i_dff3;
            //        S_fifo_write_data_q_tmp <= S_fifo1_write_data_q_dff3;
            //    end
            //3'd4:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo1_write_data_i_dff4;
            //        S_fifo_write_data_q_tmp <= S_fifo1_write_data_q_dff4;
            //    end
            //3'd5:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo1_write_data_i_dff5;
            //        S_fifo_write_data_q_tmp <= S_fifo1_write_data_q_dff5;
            //    end
            //3'd6:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo1_write_data_i_dff6;
            //        S_fifo_write_data_q_tmp <= S_fifo1_write_data_q_dff6;
            //    end
            //3'd7:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo1_write_data_i_dff7;
            //        S_fifo_write_data_q_tmp <= S_fifo1_write_data_q_dff7;
            //    end
            //default:
            //    begin
            //        S_fifo_write_data_i_tmp <= S_fifo1_write_data_i_dff3;
            //        S_fifo_write_data_q_tmp <= S_fifo1_write_data_q_dff3;
            //    end
            //endcase
        end
    end
`ifdef ANLOGIC_DR1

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
                   .aempty                          (),
                   .full_flag                       (),
                   .afull                           (),
                   .valid                           (),
                   .overflow                        (),
                   .underflow                       (),
                   .wr_success                      (),
                   .rdusedw                         (S_rd_data_count),
                   .wrusedw                         (S_wr_data_count),
                   .wr_rst_done                     (),
                   .rd_rst_done                     ()
               );
    // 写时钟域生成一个“复位忙”窗口
    reg [4:0] rst_busy_cnt;
    reg       S_data_fifo_wr_rst_busy_r;

    always @(posedge I_bbp_clk or negedge I_reset_n) begin
        if(!I_reset_n) begin
            rst_busy_cnt <= 5'd0;
            S_data_fifo_wr_rst_busy_r <= 1'b1;
        end
        else begin
            // 复位释放后保持 busy 一段时间
            if (rst_busy_cnt != 5'd31) begin
                rst_busy_cnt <= rst_busy_cnt + 1'b1;
                S_data_fifo_wr_rst_busy_r <= 1'b1;
            end
            else begin
                S_data_fifo_wr_rst_busy_r <= 1'b0;
            end
        end
    end

    assign S_data_fifo_wr_rst_busy = S_data_fifo_wr_rst_busy_r;

`else
    FIFO_50 FIFO_50_U1 (
                .rst               (!I_reset_n      ),
                .wr_clk            (I_bbp_clk                      ),
                .rd_clk            (I_sys_clk                      ),
                .din               ({18'b0,S_ensm_pin_control,S_fifo_write_data_q_tmp[13:0],S_fifo_write_data_i_tmp}),
                .wr_en             (S_fifo_write_en_tmp                ),
                .rd_en             (S_data_fifo_read_en            ),
                .dout              (S_data_fifo_data               ),
                .full              (                               ),
                .empty             (S_data_fifo_empty              ),
                .rd_data_count     (S_rd_data_count                ),
                .wr_data_count     (S_wr_data_count                ),
                .wr_rst_busy       (S_data_fifo_wr_rst_busy        ),
                .rd_rst_busy       (                               )
            );
`endif



generate if (CMOS_LVDS == 1) begin

            always@(posedge I_bbp_clk) begin
                if(S_fifo1_write_en_dff0) begin
                    S_fifo1_write_data_i_tmp <= S_fifo1_write_data_i_dff0;
                    S_fifo1_write_data_q_tmp <= S_fifo1_write_data_q_dff0;
                    //case(r_RX2_DATA_SEL)
                    //3'd0:
                    //    begin
                    //        S_fifo1_write_data_i_tmp <= S_fifo1_write_data_i_dff0;
                    //        S_fifo1_write_data_q_tmp <= S_fifo1_write_data_q_dff0;
                    //    end
                    //3'd1:
                    //    begin
                    //        S_fifo1_write_data_i_tmp <= S_fifo1_write_data_i_dff1;
                    //        S_fifo1_write_data_q_tmp <= S_fifo1_write_data_q_dff1;
                    //    end
                    //3'd2:
                    //    begin
                    //        S_fifo1_write_data_i_tmp <= S_fifo1_write_data_i_dff2;
                    //        S_fifo1_write_data_q_tmp <= S_fifo1_write_data_q_dff2;
                    //    end
                    //3'd3:
                    //    begin
                    //        S_fifo1_write_data_i_tmp <= S_fifo1_write_data_i_dff3;
                    //        S_fifo1_write_data_q_tmp <= S_fifo1_write_data_q_dff3;
                    //    end
                    //3'd4:
                    //    begin
                    //        S_fifo1_write_data_i_tmp <= S_fifo1_write_data_i_dff4;
                    //        S_fifo1_write_data_q_tmp <= S_fifo1_write_data_q_dff4;
                    //    end
                    //3'd5:
                    //    begin
                    //        S_fifo1_write_data_i_tmp <= S_fifo1_write_data_i_dff5;
                    //        S_fifo1_write_data_q_tmp <= S_fifo1_write_data_q_dff5;
                    //    end
                    //3'd6:
                    //    begin
                    //        S_fifo1_write_data_i_tmp <= S_fifo1_write_data_i_dff6;
                    //        S_fifo1_write_data_q_tmp <= S_fifo1_write_data_q_dff6;
                    //    end
                    //3'd7:
                    //    begin
                    //        S_fifo1_write_data_i_tmp <= S_fifo1_write_data_i_dff7;
                    //        S_fifo1_write_data_q_tmp <= S_fifo1_write_data_q_dff7;
                    //    end
                    //default:
                    //    begin
                    //        S_fifo1_write_data_i_tmp <= S_fifo1_write_data_i_dff3;
                    //        S_fifo1_write_data_q_tmp <= S_fifo1_write_data_q_dff3;
                    //    end
                    //endcase
                end
            end



`ifdef ANLOGIC_DR1

            DR1_SOFT_FIFO50 FIFO_50_U11
                       (
                           .wrst                            (!I_reset_n),
                           .rrst                            (!I_reset_n),
                           .di                              ({18'b0,S_ensm_pin_control,S_fifo_write_data_q_tmp[13:0],S_fifo_write_data_i_tmp}),
                           .clkw                            (I_bbp_clk),
                           .clkr                            (I_sys_clk),
                           .we                              (S_fifo_write_en_tmp ),
                           .re                              (S_data_fifo_read_en),
                           .dout                            (S_data_fifo_datadata ),
                           .empty_flag                      (),
                           .aempty                          (),
                           .full_flag                       (),
                           .afull                           (),
                           .valid                           (),
                           .overflow                        (),
                           .underflow                       (),
                           .wr_success                      (),
                           .rdusedw                         (),
                           .wrusedw                         (),
                           .wr_rst_done                     (),
                           .rd_rst_done                     ()
                       );
`else
            FIFO_50 FIFO_50_U11 (
                        .rst               (!I_reset_n      ),
                        .wr_clk            (I_bbp_clk                      ),
                        .rd_clk            (I_sys_clk                      ),
                        .din               ({18'b0,S_ensm_pin_control,S_fifo1_write_data_q_tmp[13:0],S_fifo1_write_data_i_tmp}),
                        .wr_en             (S_fifo_write_en_tmp                ),
                        .rd_en             (S_data_fifo_read_en            ),
                        .dout              (S_data_fifo_datadata           ),
                        .full              (                               ),
                        .empty             (                               ),
                        .rd_data_count     (                               ),
                        .wr_data_count     (                               )
                    );
`endif

        end
    endgenerate


    always@(posedge I_sys_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_data_fifo_read_en <= 1'b0;
        else if((S_rd_data_count > 8'd40) & I_READ_EN)
            S_data_fifo_read_en <= 1'b1;
        else
            S_data_fifo_read_en <= 1'b0;
    end
    always@(posedge I_sys_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_data_fifo_data_en <= 1'b0;
        else
            S_data_fifo_data_en <= S_data_fifo_read_en;
    end

    //    assign   O_qec_data_out_i = {1'b0,S_fifo_write_data_i[11:0],3'b0};
    //    assign   O_qec_data_out_q = {1'b0,S_fifo_write_data_q[11:0],3'b0};
    //    FIFO_50 FIFO_50_U2 (
    //        .rst               (!I_reset_n                     ),
    //        .wr_clk            (I_qec_clk                      ),
    //        .rd_clk            (I_sys_clk                      ),
    //        .din               ({18'b0,4'b0,I_qec_data_in_q[11:0],4'b1,I_qec_data_in_i[11:0]}),
    //        .wr_en             (1'b1                           ),
    //        .rd_en             (S_data_qec_fifo_read_en        ),
    //        .dout              (S_data_qec_fifo_data           ),
    //        .full              (                               ),
    //        .empty             (S_data_qec_fifo_empty          ),
    //        .rd_data_count     (S_rd_data_qec_count            ),
    //        .wr_data_count     (S_wr_data_qec_count            )
    //    );
    //
    //    always@(posedge I_sys_clk or negedge I_reset_n)
    //    begin
    //        if(!I_reset_n)
    //            S_data_qec_fifo_read_en <= 1'b0;
    //        else if((S_rd_data_qec_count > 7'd40) & I_READ_EN)
    //            S_data_qec_fifo_read_en <= 1'b1;
    //        else
    //            S_data_qec_fifo_read_en <= 1'b0;
    //    end
    //    always@(posedge I_sys_clk or negedge I_reset_n)
    //    begin
    //        if(!I_reset_n)
    //            S_data_qec_fifo_data_en <= 1'b0;
    //        else
    //            S_data_qec_fifo_data_en <= S_data_qec_fifo_read_en;
    //    end

    //==================================================DC tracking======================================
    //==================================================DC tracking======================================
    //==================================================DC tracking======================================
    /*
        //afifo_24w512d_24w512d
        FIFO_50 U_CH0_FIFO (
            .rst               (!I_reset_n  ),
            .wr_clk            (I_bbp_clk                      ),
            .rd_clk            (I_qec_clk                      ),
            .din               ({18'b0,2'b0,S_fifo0_write_data_q[13:0],S_fifo0_write_data_i}),
            .wr_en             (S_fifo0_write_en                ),
            .rd_en             (1'b1            ),
            .dout              (S_data_fifo0_data               ),
            .full              (                               ),
            .empty             (S_data_fifo0_empty              ),
            .rd_data_count     (S_fifo0_rd_data_count                ),
            .wr_data_count     (                ),
            .wr_rst_busy       (        ),
            .rd_rst_busy       (                               ) 
        );
        
        FIFO_50 U_CH1_FIFO (
            .rst               (!I_reset_n  ),
            .wr_clk            (I_bbp_clk                      ),
            .rd_clk            (I_qec_clk                      ),
            .din               ({18'b0,2'b0,S_fifo1_write_data_q[13:0],S_fifo1_write_data_i}),
            .wr_en             (S_fifo1_write_en                ),
            .rd_en             (1'b1            ),
            .dout              (S_data_fifo1_data               ),
            .full              (                               ),
            .empty             (        ),
            .rd_data_count     (        ),
            .wr_data_count     (        ),
            .wr_rst_busy       (        ),
            .rd_rst_busy       (                               ) 
        );
     
    //    always@(posedge I_qec_clk or negedge I_reset_n)
    //    begin
    //        if(!I_reset_n)
    //            S_data_fifo0_read_en <= 1'b0;
    //        else if((S_fifo0_rd_data_count > 8'd40) & I_READ_EN)
    //            S_data_fifo0_read_en <= 1'b1;
    //        else
    //            S_data_fifo0_read_en <= 1'b0;
    //    end
        
        assign   O_ch0_out_i = S_data_fifo0_data[11: 0];
        assign   O_ch0_out_q = S_data_fifo0_data[27:16];
        assign   O_ch1_out_i = S_data_fifo1_data[11: 0];
        assign   O_ch1_out_q = S_data_fifo1_data[27:16];
     
        FIFO_50 U_CH0_FIFO_DC_TRACKING (
            .rst               (!I_reset_n                     ),
            .wr_clk            (I_qec_clk                      ),
            .rd_clk            (I_sys_clk                      ),
            .din               ({18'b0,I_ensm_pin_control,2'b0,I_ch0_in_q[11:0],4'b1,I_ch0_in_i[11:0]}),
            .wr_en             (1'b1                           ),
            .rd_en             (S_data_dc_fifo0_read_en        ),
            .dout              (S_data_dc_fifo0_data           ),
            .full              (                               ),
            .almost_full       (                    ),
            .almost_empty      (S_data_dc_fifo0_almost_empty),
            .empty             (S_data_dc_fifo0_empty          ),
            .rd_data_count     (             ),
            .wr_data_count     (             )
        );
        
        FIFO_50 U_CH1_FIFO_DC_TRACKING (
            .rst               (!I_reset_n                     ),
            .wr_clk            (I_qec_clk                      ),
            .rd_clk            (I_sys_clk                      ),
            .din               ({18'b0,I_ensm_pin_control,2'b0,I_ch1_in_q[11:0],4'b1,I_ch1_in_i[11:0]}),
            .wr_en             (1'b1                           ),
            .rd_en             (S_data_dc_fifo1_read_en        ),
            .dout              (S_data_dc_fifo1_data           ),
            .full              (                               ),
            .almost_full       (                    ),
            .almost_empty      (S_data_dc_fifo1_almost_empty),
            .empty             (S_data_dc_fifo1_empty          ),
            .rd_data_count     (            ),
            .wr_data_count     (            )
        );
     
    generate
    if((CMOS_LVDS == 0) || (CMOS_LVDS == 4))
    begin : CMOS0125A_BC_2
        always@(posedge I_sys_clk or negedge I_reset_n)
        begin
            if(!I_reset_n)
                S_fifo_sel <= 1'b0;
            else if((I_BBP_MODE == 4'b000) || (I_BBP_MODE == 4'b001) || (I_BBP_MODE == 4'b101) || (I_BBP_MODE == 4'b1011))
                S_fifo_sel <= 1'b0;
            else if((I_BBP_MODE == 4'b010) && (I_adc_chan_sel[1:0] == 2'b01))
                S_fifo_sel <= 1'b0;
            else if((I_BBP_MODE == 4'b010) && (I_adc_chan_sel[1:0] == 2'b10))
                S_fifo_sel <= 1'b1;
            else if((I_BBP_MODE == 4'b010) && ( I_adc_chan_sel[1:0] == 2'b11))
                S_fifo_sel <= S_data_dc_fifo0_read_en ? 1'b1:1'b0;
            else if((I_BBP_MODE == 4'b1010) | (I_BBP_MODE == 4'b1100)) begin
                if (I_adc_chan_sel[1:0] == 2'b01)
                    S_fifo_sel <= 1'b0;
                else if ( I_adc_chan_sel[1:0] == 2'b10)    
                    S_fifo_sel <= 1'b1;
                else if ( I_adc_chan_sel[1:0] == 2'b11)
                    S_fifo_sel <= S_data_dc_fifo0_read_en ? 1'b1:1'b0;    
            end    
        end
    end
    else if(CMOS_LVDS == 1)
    begin : CMOS67_2
        always@(posedge I_sys_clk or negedge I_reset_n)
        begin
            if(!I_reset_n)
                S_fifo_sel <= 1'b0;
            else if((I_BBP_MODE == 4'b111) || ((I_BBP_MODE == 4'b110) && (I_adc_chan_sel[1:0] == 2'b01)))
                S_fifo_sel <= 1'b0;
            else if((I_BBP_MODE == 4'b110) && (I_adc_chan_sel[1:0] == 2'b10))
                S_fifo_sel <= 1'b1;
            else if((I_BBP_MODE == 4'b110) && (I_adc_chan_sel[1:0] == 2'b11))
                S_fifo_sel <= S_data_dc_fifo0_read_en ? 1'b1:1'b0;
        end
    end
    else// if(CMOS_LVDS == 2)
    begin : LVDS_3489_2
        always@(posedge I_sys_clk or negedge I_reset_n)
        begin
            if(!I_reset_n)
                S_fifo_sel <= 1'b0;
            else
                case(I_adc_chan_sel)
                2'b01:
                    if((I_BBP_MODE == 4'b0011) | (I_BBP_MODE == 4'b0100) | (I_BBP_MODE == 4'b1000) | (I_BBP_MODE == 4'b1001))
                       S_fifo_sel <= 1'b0; 
                2'b10:
                    if((I_BBP_MODE == 4'b0100) | (I_BBP_MODE == 4'b1001))
                        S_fifo_sel <= 1'b1;
                2'b11:
                    if((I_BBP_MODE == 4'b0100) || (I_BBP_MODE == 4'b1001))
                        S_fifo_sel <= S_data_dc_fifo0_read_en ? 1'b1:1'b0;
                default:
                    S_fifo_sel <= 1'b0;
                endcase
        end
    end
    endgenerate  
        
        assign S_data_dc_fifo0_read_en   = (~S_data_dc_fifo0_empty) & (~S_fifo_sel);
        assign S_data_dc_fifo1_read_en   = (~S_data_dc_fifo1_empty) & ( S_fifo_sel);
        
        always@(posedge I_sys_clk or negedge I_reset_n)
        begin
            if(!I_reset_n) begin
                S_data_fifo0_data_en <= 1'b0;
                S_data_fifo1_data_en <= 1'b0;
            end else begin
                S_data_fifo0_data_en <= S_data_dc_fifo0_read_en;
                S_data_fifo1_data_en <= S_data_dc_fifo1_read_en;
            end
        end
        
        always@(posedge I_sys_clk or negedge I_reset_n)
        begin
            if(!I_reset_n) begin
                S_data_dc_fifo_data_en <= 1'b0;
                S_data_dc_fifo_data <= 1'b0;            
                S_ch_int            <= 1'b0;
            end else begin
                S_data_dc_fifo_data_en <= S_data_fifo0_data_en | S_data_fifo1_data_en;
                if(S_data_fifo0_data_en) begin
                    S_data_dc_fifo_data <= S_data_dc_fifo0_data ;
                    S_ch_int            <= 1'b0;
                end else if(S_data_fifo1_data_en) begin
                    S_data_dc_fifo_data <= S_data_dc_fifo1_data ;
                    S_ch_int            <= 1'b1;
                end
            end
        end
    */
    //=================Check AD9364 BBP INTERFACE BIT RATE==============================================
    //    (*mark_debug = "true"*)     wire  [7:0]   S_prbs_data1 = {S_data_fifo_data[7:0]};
    //    (*mark_debug = "true"*)     wire  [7:0]   S_prbs_data2 = {S_data_fifo_data[23:16]};
    //    (*mark_debug = "true"*)     wire  [7:0]   S_prbs_data3 = {S_data_fifo_data[27:24],S_data_fifo_data[11:8]};
    //
    //    PRBS15_8_Checker_Standard PRBS15_8_Checker_Standard_U1(
    //        .I_reset_n                     (I_reset_n                ),
    //        .I_sys_clk                     (I_sys_clk                ),
    //        .I_prbs_start                  (I_prbs_start[0]          ),
    //        .I_prbs_data                   (S_prbs_data1             ),
    //        .I_prbs_data_en                (S_data_fifo_data_en      ),
    //        .O_prbs_error                  (O_prbs_error1            ),
    //        .O_prbs_error_counter          (O_prbs_error_counter1    )
    //        );
    //    PRBS15_8_Checker_Standard PRBS15_8_Checker_Standard_U2(
    //        .I_reset_n                     (I_reset_n                ),
    //        .I_sys_clk                     (I_sys_clk                ),
    //        .I_prbs_start                  (I_prbs_start[1]          ),
    //        .I_prbs_data                   (S_prbs_data2             ),
    //        .I_prbs_data_en                (S_data_fifo_data_en      ),
    //        .O_prbs_error                  (O_prbs_error2            ),
    //        .O_prbs_error_counter          (O_prbs_error_counter2    )
    //        );
    //    PRBS15_8_Checker_Standard PRBS15_8_Checker_Standard_U3(
    //        .I_reset_n                     (I_reset_n                ),
    //        .I_sys_clk                     (I_sys_clk                ),
    //        .I_prbs_start                  (I_prbs_start[2]          ),
    //        .I_prbs_data                   (S_prbs_data3             ),
    //        .I_prbs_data_en                (S_data_fifo_data_en      ),
    //        .O_prbs_error                  (O_prbs_error3            ),
    //        .O_prbs_error_counter          ()//O_prbs_error_counter3    )
    //        );

    always@(posedge I_sys_clk or negedge I_reset_n) begin
        if(!I_reset_n) begin
            S_ch_sel <= 1'b0;
        end
        else begin
            if((I_BBP_MODE == 4'b100) || (I_BBP_MODE == 4'b1001)) begin
                if(I_adc_chan_sel == 2'b01) begin
                    S_ch_sel <= 1'b0;
                end
                else if(I_adc_chan_sel == 2'b10) begin
                    S_ch_sel <= 1'b1;
                end
                else if(S_data_fifo_read_en) begin
                    S_ch_sel <= ~S_ch_sel;
                end
            end
            else begin
                S_ch_sel <= 1'b0;
            end
        end
    end

    always@(posedge I_sys_clk or negedge I_reset_n) begin
        if(!I_reset_n) begin
            S_ch0_data_valid <= 1'b0;
            S_ch1_data_valid <= 1'b0;
        end
        else begin
            S_ch0_data_valid <= S_data_fifo_read_en & (~S_ch_sel);
            S_ch1_data_valid <= S_data_fifo_read_en &   S_ch_sel ;
        end
    end

    prbs_seq_checker_IQ U0_PRBS_SEQ_CHECKER_IQ(
                            .clk                            (I_sys_clk                ),
                            .reset_n                        (I_reset_n                ),
                            .check_start                    (I_prbs_start[0]          ),
                            .data_valid                     (S_ch0_data_valid         ),
                            .prbs_data_i                    (S_data_fifo_data[11:0]   ),
                            .prbs_data_q                    (S_data_fifo_data[27:16]  ),
                            .check_status                   (O_ch0_check_status       ),
                            .matched_counter                (O_ch0_matched_counter    )
                        );

    prbs_seq_checker_IQ U1_PRBS_SEQ_CHECKER_IQ(
                            .clk                            (I_sys_clk                ),
                            .reset_n                        (I_reset_n                ),
                            .check_start                    (I_prbs_start[0]          ),
                            .data_valid                     (S_ch1_data_valid         ),
                            .prbs_data_i                    (S_data_fifo_data[11:0]   ),
                            .prbs_data_q                    (S_data_fifo_data[27:16]  ),
                            .check_status                   (O_ch1_check_status       ),
                            .matched_counter                (O_ch1_matched_counter    )
                        );

    //=================Check LVDS MODE34@LTE100 FIFO_WRITE_EN ==============================================
    //wire           S_monitor_flag     ;
    //reg    [2:0]   S_monitor_flag_dly ;
    //reg            S_first_flag       ;
    //reg            S_fifo_write_en_dly;
    //reg            S_write_en_gen     ;
    //reg    [31:0]  S_monitor_counter  ;
    //
    //assign         S_monitor_flag        = I_prbs_start[2];
    //assign         O_prbs_error_counter3 = S_monitor_counter;
    //always@(posedge I_bbp_clk or negedge I_reset_n)
    //begin
    //    if(!I_reset_n)
    //        S_monitor_flag_dly <= 3'b0;
    //    else
    //        S_monitor_flag_dly <= {S_monitor_flag_dly[1:0],S_monitor_flag};
    //end
    //
    //always@(posedge I_bbp_clk or negedge I_reset_n)
    //begin
    //    if(!I_reset_n)
    //        S_first_flag <= 1'b0;
    //    else if(~S_monitor_flag_dly[2] & S_monitor_flag_dly[1])
    //        S_first_flag <= 1'b1;
    //    else if(~S_fifo_write_en & S_fifo_write_en_dly & S_first_flag)
    //        S_first_flag <= 1'b0;
    //    else
    //        S_first_flag <= S_first_flag;
    //end
    //
    //always@(posedge I_bbp_clk or negedge I_reset_n)
    //begin
    //    if(!I_reset_n)
    //        S_fifo_write_en_dly <= 1'b0;
    //    else
    //        S_fifo_write_en_dly <= S_fifo_write_en;
    //end
    //always@(posedge I_bbp_clk or negedge I_reset_n)
    //begin
    //    if(!I_reset_n)
    //        S_write_en_gen <= 1'b0;
    //    else if(~S_fifo_write_en & S_fifo_write_en_dly & S_first_flag)
    //        S_write_en_gen <= 1'b1;
    //    else
    //        S_write_en_gen <= ~S_write_en_gen;
    //end
    //
    //always@(posedge I_bbp_clk or negedge I_reset_n)
    //begin
    //    if(!I_reset_n)
    //        S_monitor_counter <= 32'b0;
    //    else if(~S_monitor_flag_dly[2] & S_monitor_flag_dly[1])
    //        S_monitor_counter <= 32'b0;
    //    else if(~S_first_flag & (S_write_en_gen != S_fifo_write_en))
    //        S_monitor_counter <= S_monitor_counter + 1'b1;
    //    else
    //        S_monitor_counter <= S_monitor_counter;
    //end


    //OUTPUT SELECT=====================================================================================
    always@(posedge I_sys_clk or negedge I_reset_n) begin
        if(!I_reset_n) begin
            S_data_i  <= 16'b0;
            S_data_q  <= 16'b0;
            S_data_en <= 1'b0;
        end
        //        else if(I_adda_loopback[1:0] == 2'b11)
        //        begin
        //            S_data_i  <= S_data_qec_fifo_data[15:0] ;
        //            S_data_q  <= S_data_qec_fifo_data[31:16];
        //            S_data_en <= S_data_qec_fifo_data_en    ;
        //        end
        else begin
            S_data_i  <= S_data_fifo_data[15:0] ;
            S_data_q  <= {S_data_fifo_data[31:30],1'b0,S_data_fifo_data[28:16]};
            S_data_en <= S_data_fifo_data_en;
            S_data_ch0_ch1 <= S_data_fifo_data[29];
        end
    end

    always@(posedge I_sys_clk or negedge I_reset_n) begin
        if(!I_reset_n) begin
            S_data_ii   <= 16'b0;
            S_data_qq   <= 16'b0;
            S_data_enen <= 1'b0 ;
        end
        else begin
            S_data_ii   <= S_data_fifo_datadata[15:0] ;
            S_data_qq   <= {S_data_fifo_datadata[31:30],1'b0,S_data_fifo_datadata[28:16]};
            S_data_enen <= S_data_fifo_data_en;
        end
    end

    //    always@(posedge I_sys_clk or negedge I_reset_n)
    //    begin
    //        if(!I_reset_n)
    //        begin
    //            S_ch0_data_i   <= 12'b0;
    //            S_ch0_data_q   <= 12'b0;
    //            S_ch0_data_en  <= 1'b0 ;
    //            S_ch1_data_i   <= 12'b0;
    //            S_ch1_data_q   <= 12'b0;
    //        end
    //        else
    //        begin
    //            S_ch0_data_i   <= S_data_fifo_data[11:0] ;
    //            S_ch0_data_q   <= S_data_fifo_data[27:16];
    //            S_ch0_data_en  <= S_data_fifo_data_en;
    //            S_ch1_data_i   <= S_data_fifo_datadata[11:0] ;
    //            S_ch1_data_q   <= S_data_fifo_datadata[27:16];
    //        end
    //    end

    assign   O_data_i  = S_data_i ;
    assign   O_data_q  = S_data_q ;
    assign   O_data_en = S_data_en;
    assign   O_data_ch0_ch1 = S_data_ch0_ch1;

    //    assign   O_ch0_data_i = S_ch0_data_i;
    //    assign   O_ch0_data_q = S_ch0_data_q;
    //    assign   O_ch1_data_i = S_ch1_data_i;
    //    assign   O_ch1_data_q = S_ch1_data_q;



    reg             S_fifo64_write_flag ;
    reg             S_fifo64_write_en   ;// synthesis MARK_DEBUG = true
    reg    [63:0]   S_fifo64_write_data ;// synthesis MARK_DEBUG = true
    wire            S_fifo64_full       ;
    wire            S_wr_rst_busy       ;
    always@(posedge I_sys_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_fifo64_write_flag <= 1'b0;
        else if(S_wr_rst_busy == 1'b1)
            S_fifo64_write_flag <= 1'b0;
        else if(S_data_en) begin
            if((I_BBP_MODE == 4'b100) || (I_BBP_MODE == 4'b1001)) begin
                if(I_adc_chan_sel == 2'b11) begin
                    if (~S_data_ch0_ch1)
                        S_fifo64_write_flag <= 1'b1;
                    else
                        S_fifo64_write_flag <= 1'b0;
                end
                else begin
                    S_fifo64_write_flag <= ~S_fifo64_write_flag;
                end
            end
            else begin
                S_fifo64_write_flag <= ~S_fifo64_write_flag;
            end
        end
        else
            S_fifo64_write_flag <= S_fifo64_write_flag;
    end

    always@(posedge I_sys_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_fifo64_write_en <= 1'b0;
        else if(S_wr_rst_busy == 1'b1)
            S_fifo64_write_en <= 1'b0;
        else if(I_BBP_MODE == 4'b110)
            S_fifo64_write_en <= S_data_en;
        else if(S_data_en & S_fifo64_write_flag)
            S_fifo64_write_en <= 1'b1;
        else
            S_fifo64_write_en <= 1'b0;
    end

    always@(posedge I_sys_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            S_fifo64_write_data <= 64'b0;
        else if(I_BBP_MODE == 4'b110)
            S_fifo64_write_data <= {S_data_qq,S_data_ii,S_data_q,S_data_i};
        else if(S_data_en)
            S_fifo64_write_data <= {S_data_q,S_data_i,S_fifo64_write_data[63:32]};
        else
            S_fifo64_write_data <= S_fifo64_write_data;
    end
`ifdef ANLOGIC_DR1
    Soft_FIFO_64 FIFO_64_U1(
               .wrst                   (!I_reset_n | !I_fifo_reset),
               .rrst           		(!I_reset_n | !I_fifo_reset),
               .di             		(S_fifo64_write_data),
               .clkw           		(I_sys_clk),
               .clkr           		(I_sys_clk),
               .we             		(S_fifo64_write_en),
               .re             		(I_fifo64_read_en),
               .dout           		(O_fifo64_read_data),
               .empty_flag     		(),
               .full_flag      		(),
               .wrusedw        		(),
               .rdusedw                (O_fifo64_data_count)
           );

    wire fifo64_rst_n = I_reset_n & I_fifo_reset;   // 1=不复位, 0=复位中(低有效复位)

    reg [4:0] fifo64_rst_cnt;
    reg       S_wr_rst_busy_r;

    always @(posedge I_sys_clk or negedge fifo64_rst_n) begin
        if(!fifo64_rst_n) begin
            fifo64_rst_cnt   <= 5'd0;
            S_wr_rst_busy_r  <= 1'b1;
        end
        else begin
            // 复位释放后 busy 保持 32 拍（可改）
            if (fifo64_rst_cnt != 5'd31) begin
                fifo64_rst_cnt  <= fifo64_rst_cnt + 1'b1;
                S_wr_rst_busy_r <= 1'b1;
            end
            else begin
                S_wr_rst_busy_r <= 1'b0;
            end
        end
    end

    assign S_wr_rst_busy = S_wr_rst_busy_r;

`else
    FIFO_64 FIFO_64_U1 (
                .rst               (!I_reset_n | !I_fifo_reset     ),
                .wr_clk            (I_sys_clk                      ),
                .rd_clk            (I_sys_clk                      ),
                .din               (S_fifo64_write_data            ),
                .wr_en             (S_fifo64_write_en              ),
                .rd_en             (I_fifo64_read_en               ),
                .dout              (O_fifo64_read_data             ),
                .full              (S_fifo64_full                  ),
                .empty             (                               ),
                .rd_data_count     (O_fifo64_data_count            ),
                .wr_data_count     (                               ),
                .almost_full       (                               ),
                .almost_empty      (                               ),
                .wr_rst_busy       (S_wr_rst_busy                  ),
                .rd_rst_busy       (                               )
            );
`endif

    always@(posedge I_sys_clk or negedge I_reset_n) begin
        if(!I_reset_n)
            O_fifo64_read_data_en <= 1'b0;
        else if(I_fifo64_read_en)
            O_fifo64_read_data_en <= 1'b1;
        else
            O_fifo64_read_data_en <= 1'b0;
    end

    assign   O_rd_data_count  = S_rd_data_count;
    assign   O_fifo64_overflow      = S_fifo64_write_en & S_fifo64_full;


    assign   O_ch0_data_i  = S_fifo64_write_data[11: 0] ;
    assign   O_ch0_data_q  = S_fifo64_write_data[27:16] ;
    assign   O_ch1_data_i  = S_fifo64_write_data[43:32] ;
    assign   O_ch1_data_q  = S_fifo64_write_data[59:48] ;
    assign   O_ch_data_en  = S_fifo64_write_en;
    assign   O_dbg_p0_data_i = S_P0_DATA_I;
    assign   O_dbg_p0_data_q = S_P0_DATA_Q;

`ifdef ANLOGIC_DR1
    // probe0/1 抓取 IDDR 后拼接得到的 12bit I/Q；probe2 同时观察原始和采样后的 frame。
    IQwatcher U_IQwatcher (
                  .probe0 (S_P0_DATA_I),
                  .probe1 (S_P0_DATA_Q),
                  .probe2 ({I_RX_FRAME, S_RX_FRAME_P}),
                  .probe3 (S_P0_DATA_P),
                  .probe4 (S_P0_DATA_N),
                  .clk    (I_bbp_clk)
              );

    ADC_RXFIFO_50_CWC U_ADC_RXFIFO_50_CWC (
                  .probe0 (S_data_fifo_data),
                  .probe1 (S_data_fifo_read_en),
                  .probe2 (S_rd_data_count),
                  .clk    (I_sys_clk)
              );
`endif


endmodule
