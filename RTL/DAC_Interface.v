`define ANLOGIC_DR1 1
module DAC_Interface    
    #(
        parameter   CMOS_LVDS   =  0
    )
    (
input                I_sys_clk         ,
input                I_bbp_clk         ,
input                I_qec_clk         ,
input                I_reset_n         ,
input       [ 3:0]   I_BBP_MODE        ,
input       [ 1:0]   I_dac_chan_sel    ,
input       [15:0]   I_dac_test        ,
input       [ 3:0]   I_dac_control     ,
input                I_source_sel      ,     //1:CPU_DDR   0:FPGA_BRAM
input                I_FB_CLK_EN       ,
input                I_TX_FRAME_EN     ,
input       [15:0]   I_prbs_seq_Q_key  ,
output  reg          O_input_ready     ,
input               swap_port_sel        ,     

input       [15:0]   I_data_i          ,     //来自RX_ADC的数据    经过滤波或者不滤波
input       [15:0]   I_data_q          ,     //来自RX_ADC的数据    经过滤波或者不滤波
input                I_data_en         ,     //来自RX_ADC的数据    经过滤波或者不滤波
input                I_data_ch0_ch1    ,     //0 表示ch1,1表示ch2
input       [15:0]   I_data1_i         ,     //来自FPGA的BRAM      经过滤波或者不滤波
input       [15:0]   I_data1_q         ,     //来自FPGA的BRAM      经过滤波或者不滤波
input                I_data1_en        ,     //来自FPGA的BRAM      经过滤波或者不滤波
input                I_data1_ch0_ch1   ,     //0 表示ch1,1表示ch2

input       [63:0]   I_data2           ,     //来自CPU的DDR    
input                I_data2_en        ,     //来自CPU的DDR    
output      [10:0]   O_fifo64_data_count,    //来自CPU的DDR     

output      [15:0]   O_qec_data_out_i  ,
output      [15:0]   O_qec_data_out_q  ,
input       [15:0]   I_qec_data_in_i   ,
input       [15:0]   I_qec_data_in_q   ,

output      [11:0]   O_P1_DATA12       ,
output reg  [11:0]   O_P1_DATA12_1     ,
output      [23:0]   O_P1_DATA24       ,
output               O_P1_FRAME        ,
output               O_P1_FRAME_1      ,
output               O_TX_CLK          ,

input        [ 1:0]  I_TDD_Control     ,
output reg   [ 1:0]  O_ensm_pin_control,

output      [7:0]    O_wr_data_count   ,
input                I_prbs_start      ,
output      [31:0]   O_prbs_error_counter1
    );

    reg   [ 3:0]    S_BBP_MODE   ;
    reg   [ 1:0]    S_dac_chan_sel   ;
    
always@(posedge I_bbp_clk)
begin
    S_BBP_MODE           <=  I_BBP_MODE;
    S_dac_chan_sel       <=  I_dac_chan_sel;
end

    //============================制造测试数据======================================================
    //============================制造测试数据======================================================
    //============================制造测试数据======================================================
reg    [15:0]  S_dac_i_data       ;
reg    [15:0]  S_dac_q_data       ;
reg    [15:0]  S_dac_data_counter ;
reg    [15:0]  S_dac_data_counter1;
wire   [11:0]  S_prbs_data_I      ;
wire   [11:0]  S_prbs_data_Q      ;
reg            S_prbs_data_en     ;
reg            S_dac_iq_en        ;
reg            S_ch0_ch1_int        ;
    always@(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_dac_data_counter  <= 16'h0;
        else if(O_input_ready)
            S_dac_data_counter  <= S_dac_data_counter + 1'b1;
        else
            S_dac_data_counter  <= S_dac_data_counter;
    end
    always@(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_dac_data_counter1  <= 16'h0;
        else if(O_input_ready)
            S_dac_data_counter1  <= S_dac_data_counter1 - 1'b1;
        else
            S_dac_data_counter1  <= S_dac_data_counter1;
    end

//    PRBS15_8_Generator_Standard PRBS15_8_Generator_Standard_U1(
//        .I_reset_n                     (I_reset_n                ),
//        .I_sys_clk                     (I_sys_clk                ),
//        .I_prbs_en                     (O_input_ready            ),
//        .I_pattern_invert              (1'b0                     ),
//        .O_prbs_data                   (S_prbs8_data             ),
//        .O_prbs_data_en                (S_prbs_data_en          )
//        );
        
    prbs_generator_IQ U_PRBS_GENERATOR_IQ(
        .clk                        (I_sys_clk                ),
        .rst_n                      (I_reset_n                ),
        .prbs_gen_en                (O_input_ready            ),
        .prbs_seq_Q_key             (I_prbs_seq_Q_key         ),
        .prbs_data_I                (S_prbs_data_I            ),
        .prbs_data_Q                (S_prbs_data_Q            )
        );
    
    always@(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_prbs_data_en  <= 1'b0;
        else
            S_prbs_data_en  <= O_input_ready;
    end        

    always@(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
        begin
            S_dac_i_data  <= 16'b0;
            S_dac_q_data  <= 16'b0;
            S_dac_iq_en   <= 1'b0 ;
            S_ch0_ch1_int   <= 1'b0 ;
        end
        else if(I_dac_control[2] == 1'b1)     //RX_LOOP
        begin
            S_dac_i_data  <= I_data_i[15:0];
            S_dac_q_data  <= I_data_q[15:0];
            S_dac_iq_en   <= I_data_en ;
            S_ch0_ch1_int <= I_data_ch0_ch1 ;
        end
        else if(I_dac_control[1:0] == 2'b00)   //DDS
        begin
            S_dac_i_data  <= I_dac_test[15:0];
            S_dac_q_data  <= I_dac_test[15:0];
            S_dac_iq_en   <= S_prbs_data_en ;
            S_ch0_ch1_int <= 1'b0 ;
        end
        else if(I_dac_control[1:0] == 2'b01)  //COUNTER
        begin
            S_dac_i_data  <= S_dac_data_counter ;
            S_dac_q_data  <= S_dac_data_counter1;
            S_dac_iq_en   <= S_prbs_data_en    ;
            S_ch0_ch1_int <= 1'b0 ;
        end
        else if(I_dac_control[1:0] == 2'b10)   //PRBS
        begin
            S_dac_i_data  <= {4'd0,S_prbs_data_I};
            S_dac_q_data  <= {4'd0,S_prbs_data_Q};
            S_dac_iq_en   <= S_prbs_data_en            ;
            S_ch0_ch1_int <= 1'b0 ;
        end
        else if(I_dac_control[1:0] == 2'b11)   //TX BRAM
        begin
            S_dac_i_data  <= I_data1_i[15:0];
            S_dac_q_data  <= I_data1_q[15:0];
            S_dac_iq_en   <= I_data1_en     ;
            S_ch0_ch1_int <= I_data1_ch0_ch1 ;
        end
        else
        begin
            S_dac_i_data  <= S_dac_i_data;
            S_dac_q_data  <= S_dac_q_data;
            S_dac_iq_en   <= 1'b0        ;
            S_ch0_ch1_int   <= 1'b0 ;
        end
    end
    //============================制造测试数据======================================================
    //============================制造测试数据======================================================
    //============================制造测试数据======================================================



    //===============来自TX的数据=======================================================================
    //===============来自TX的数据=======================================================================
    //===============来自TX的数据=======================================================================
reg              S_data_fifo_read_en       ;
reg              S_fifo_sel_tmp      ;
reg              S_data_fifo0_read_en_dff      ;
reg              S_data_fifo1_read_en_dff      ;
wire  [49:0]     S_data_fifo_data0         ;
wire  [49:0]     S_data_fifo_data1         ;
wire  [31:0]     S_data_fifo_data2         ;
reg   [31:0]     S_data_fifo_data3         ;
reg   [31:0]     S_data_fifo_data          ;
wire             S_data_fifo_full          ;
wire             S_data_fifo_empty         ;
wire   [7:0]     S_rd_data_count           ;
wire   [7:0]     S_wr_data_count           ;
wire   [7:0]     S_rd_data_count1          ;
reg              S_data_fifo_read_begin    ;
reg    [2:0]     S_read_cycle              ;
wire   [11:0]    S_fifo64_rd_data_count    ;

wire  [49:0]     S_data_qec_fifo_data      ;    
wire             S_data_qec_fifo_empty     ; 
wire   [7:0]     S_rd_data_qec_count       ; 
wire   [7:0]     S_wr_data_qec_count       ;
reg              S_data_qec_fifo_read_begin;


`ifdef ANLOGIC_DR1 


       DR1_SOFT_FIFO50 FIFO_50_U0
    (
      .wrst                            (!I_reset_n),
      .rrst                            (!I_reset_n),
      .di                              ({18'b0,S_dac_q_data,S_dac_i_data}),
      .clkw                            (I_sys_clk),
      .clkr                            (I_bbp_clk),
      .we                              (S_dac_iq_en & (~S_ch0_ch1_int) ),
      .re                              (S_data_fifo_read_en & (~S_fifo_sel)),
      .dout                            (S_data_fifo_data0  ),
      .empty_flag                      (S_data_fifo_empty ),
      .aempty                          (),
      .full_flag                       (S_data_fifo_full),
      .afull                           (),
      .valid                           (),
      .overflow                        (),
      .underflow                       (),
      .wr_success                      (),
      .rdusedw                         ((S_rd_data_count)),
      .wrusedw                         (S_wr_data_count),
      .wr_rst_done                     (),
      .rd_rst_done                     ()
    ); 

       DR1_SOFT_FIFO50 FIFO_50_U1
    (
      .wrst                            (!I_reset_n),
      .rrst                            (!I_reset_n),
      .di                              ({18'b0,S_dac_q_data,S_dac_i_data}),
      .clkw                            (I_sys_clk),
      .clkr                            (I_bbp_clk),
      .we                              (S_dac_iq_en & ( S_ch0_ch1_int) ),
      .re                              (S_data_fifo_read_en & ( S_fifo_sel)),
      .dout                            (S_data_fifo_data1  ),
      .empty_flag                      ( ),
      .aempty                          (),
      .full_flag                       (),
      .afull                           (),
      .valid                           (),
      .overflow                        (),
      .underflow                       (),
      .wr_success                      (),
      .rdusedw                         (S_rd_data_count1),
      .wrusedw                         (),
      .wr_rst_done                     (),
      .rd_rst_done                     ()
    ); 
    
    Soft_FIFO_64 FIFO_64_32_U(
  		.wrst                   (!I_reset_n),
  		.rrst           		(!I_reset_n),
  		.di             		({I_data2[31:0],I_data2[63:32]}),
  		.clkw           		(I_sys_clk),
  		.clkr           		(I_bbp_clk),
  		.we             		(I_data2_en),
  		.re             		(S_data_fifo_read_en),
  		.dout           		(S_data_fifo_data2),
  		.empty_flag     		(),
  		.full_flag      		(),
  		.wrusedw        		(O_fifo64_data_count),
  		.rdusedw                (S_fifo64_rd_data_count)
    );

`else


    //来自其他源头
    FIFO_50 FIFO_50_U0 (
        .rst                     (!I_reset_n                     ),
        .wr_clk                  (I_sys_clk                      ),
        .rd_clk                  (I_bbp_clk                      ),
        .din                     ({18'b0,S_dac_q_data,S_dac_i_data}),
        .wr_en                   (S_dac_iq_en & (~S_ch0_ch1_int) ),
        .rd_en                   (S_data_fifo_read_en & (~S_fifo_sel) ),
        .dout                    (S_data_fifo_data0              ),
        .full                    (S_data_fifo_full               ),
        .empty                   (S_data_fifo_empty              ),
        .rd_data_count           (S_rd_data_count                ),
        .wr_data_count           (S_wr_data_count                )
    );
    
    FIFO_50 FIFO_50_U1 (
        .rst                     (!I_reset_n                     ),
        .wr_clk                  (I_sys_clk                      ),
        .rd_clk                  (I_bbp_clk                      ),
        .din                     ({18'b0,S_dac_q_data,S_dac_i_data}),
        .wr_en                   (S_dac_iq_en & ( S_ch0_ch1_int) ),
        .rd_en                   (S_data_fifo_read_en & ( S_fifo_sel) ),
        .dout                    (S_data_fifo_data1              ),
        .full                    (               ),
        .empty                   (              ),
        .rd_data_count           (S_rd_data_count1                ),
        .wr_data_count           (                )
    );

    //来自CPU的DDR其他
    FIFO_64_32 FIFO_64_32_U (
        .rst                     (!I_reset_n                     ), 
        .wr_clk                  (I_sys_clk                      ), 
        .rd_clk                  (I_bbp_clk                      ), 
        .din                     ({I_data2[31:0],I_data2[63:32]} ),  
        .wr_en                   (I_data2_en                     ), 
        .rd_en                   (S_data_fifo_read_en            ), 
        .dout                    (S_data_fifo_data2              ), //32bit
        .full                    (                               ), 
        .empty                   (                               ), 
        .rd_data_count           (S_fifo64_rd_data_count         ), 
        .wr_data_count           (O_fifo64_data_count            ) 
    );
`endif

    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_data_fifo_read_begin <= 1'b0;
        else if(((S_rd_data_count >= 8'd20) || (S_rd_data_count1 >= 8'd20)) & ~I_source_sel)
            S_data_fifo_read_begin <= 1'b1;
        else if((S_fifo64_rd_data_count >= 12'd400) & I_source_sel)
            S_data_fifo_read_begin <= 1'b1;
        else
            S_data_fifo_read_begin <= S_data_fifo_read_begin;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n) 
            S_read_cycle <= 3'b0;
        else if(I_dac_control[3]) 
            begin
                if(S_data_qec_fifo_read_begin)
                    S_read_cycle <= S_read_cycle + 1'b1;
                else     
                    S_read_cycle <= 3'b0;
            end
        else if(S_data_fifo_read_begin)
            S_read_cycle <= S_read_cycle + 1'b1;
        else
            S_read_cycle <= 3'b0;
    end




generate
if((CMOS_LVDS == 0) || (CMOS_LVDS == 4))
begin : CMOS_0125A_BC_2
    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_data_fifo_read_en <= 1'b0;
        else if(S_data_fifo_read_begin | (S_data_qec_fifo_read_begin & I_dac_control[3]))
            if((S_BBP_MODE == 4'b000) | (S_BBP_MODE == 4'b001))
                S_data_fifo_read_en <= (S_read_cycle[0] == 1'b0);
            else if(S_BBP_MODE == 4'b010)
                S_data_fifo_read_en <= (S_read_cycle[1:0] == 2'b00);
            else if((S_BBP_MODE == 4'b101) | (S_BBP_MODE == 4'b1011))
                S_data_fifo_read_en <= 1'b1;
            else if((S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1100))
                S_data_fifo_read_en <= (S_read_cycle[0] == 1'b0);
            else
                S_data_fifo_read_en <= 1'b0;
        else
            S_data_fifo_read_en <= 1'b0;
    end
    
     always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_fifo_sel_tmp <= 1'b0;
        else if(S_data_fifo_read_begin | (S_data_qec_fifo_read_begin & I_dac_control[3]))
            if((S_BBP_MODE == 4'b000) | (S_BBP_MODE == 4'b001))
                S_fifo_sel_tmp <= 1'b0;
            else if(S_BBP_MODE == 4'b010)
                S_fifo_sel_tmp <= 1'b0;
            else if((S_BBP_MODE == 4'b101) | (S_BBP_MODE == 4'b1011) | (S_BBP_MODE == 4'b1100))
                S_fifo_sel_tmp <= 1'b0;
            else if((S_BBP_MODE == 4'b1010))
                begin
                    if(I_dac_control[2] == 1'b1) //RX_LOOP
                        case(S_dac_chan_sel)
                        2'b11:
                            if(S_read_cycle[1:0] == 2'b00)
                                S_fifo_sel_tmp <= 1'b0;
                            else if(S_read_cycle[1:0] == 2'b10)
                                S_fifo_sel_tmp <= 1'b1;
                        2'b01:
                            S_fifo_sel_tmp <= 1'b0;
                        2'b10:
                            S_fifo_sel_tmp <= 1'b1;
                        default:
                            S_fifo_sel_tmp <= 1'b0;
                        endcase
                    else
                        S_fifo_sel_tmp <= 1'b0;
                end
            else
                S_fifo_sel_tmp <= 1'b0;
        else
            S_fifo_sel_tmp <= 1'b0;
    end
    
    assign S_fifo_sel = S_fifo_sel_tmp ;
end
else if(CMOS_LVDS == 1)
begin : CMOS_67_2
    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_data_fifo_read_en <= 1'b0;
        else if(S_data_fifo_read_begin | (S_data_qec_fifo_read_begin & I_dac_control[3]))
            if((S_BBP_MODE == 4'b110) | (S_BBP_MODE == 4'b111))
                S_data_fifo_read_en <= 1'b1;
            else
                S_data_fifo_read_en <= 1'b0;
        else
            S_data_fifo_read_en <= 1'b0;
    end
    
    assign S_fifo_sel = 1'b0 ;
end
else// if(CMOS_LVDS == 2)
begin : LVDS_3489_2
    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_data_fifo_read_en <= 1'b0;
        else if(S_data_fifo_read_begin | (S_data_qec_fifo_read_begin & I_dac_control[3]))
            if(S_BBP_MODE == 4'b011)
                S_data_fifo_read_en <= (S_read_cycle[0] == 1'b0);
            else if(S_BBP_MODE == 4'b100)
                begin
                    if((I_dac_control[2] == 1'b1) && (S_dac_chan_sel == 2'b11))//RX_LOOP ,2 channel selected
                        S_data_fifo_read_en <= (S_read_cycle[1:0] == 2'b00) || (S_read_cycle[1:0] == 2'b10);
                    else
                        S_data_fifo_read_en <= (S_read_cycle[1:0] == 2'b00);
                end                
            else if(S_BBP_MODE == 4'b1000)
                S_data_fifo_read_en <= 1'b1;
            else if(S_BBP_MODE == 4'b1001)
                S_data_fifo_read_en <= (S_read_cycle[0] == 1'b0);
            else
                S_data_fifo_read_en <= 1'b0;
        else
            S_data_fifo_read_en <= 1'b0;
    end
    
    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_fifo_sel_tmp <= 1'b0;
        else if(S_data_fifo_read_begin | (S_data_qec_fifo_read_begin & I_dac_control[3]))
            if(S_BBP_MODE == 4'b011)
                S_fifo_sel_tmp <= 1'b0;
            else if(S_BBP_MODE == 4'b100)
                begin
                    if(I_dac_control[2] == 1'b1) //RX_LOOP
                        case(S_dac_chan_sel)
                        2'b11:
                            if(S_read_cycle[1:0] == 2'b00)
                                S_fifo_sel_tmp <= 1'b0;
                            else if(S_read_cycle[1:0] == 2'b10)
                                S_fifo_sel_tmp <= 1'b1;
                        2'b01:
                            S_fifo_sel_tmp <= 1'b0;
                        2'b10:
                            S_fifo_sel_tmp <= 1'b1;
                        default:
                            S_fifo_sel_tmp <= 1'b0;
                        endcase
                    else
                        S_fifo_sel_tmp <= 1'b0;
                end                
            else
                S_fifo_sel_tmp <= 1'b0;
        else
            S_fifo_sel_tmp <= 1'b0;
    end
    
    assign S_fifo_sel = S_fifo_sel_tmp ;
end
endgenerate




    always@(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            O_input_ready  <= 1'h0;
        else if((S_wr_data_count < 7'd50) & ~I_source_sel)
            O_input_ready  <= 1'h1;
        else
            O_input_ready  <= 1'h0;
    end

    always@(posedge I_bbp_clk)
    begin
        S_data_fifo0_read_en_dff <= S_data_fifo_read_en & (~S_fifo_sel) ;
        S_data_fifo1_read_en_dff <= S_data_fifo_read_en & ( S_fifo_sel) ;
    end
    
    //assign    S_data_fifo_data3 = (I_source_sel & (I_dac_control[1:0] == 2'b11)) ? S_data_fifo_data2 : S_data_fifo_data0[31:0];
    always@(posedge I_bbp_clk or negedge I_reset_n)   //优化时序，因素
    begin
        if(!I_reset_n)
            S_data_fifo_data3 <= 32'b0;
        else if(I_source_sel & (I_dac_control[1:0] == 2'b11))
            S_data_fifo_data3 <= S_data_fifo_data2;
        else if(S_data_fifo0_read_en_dff)
            S_data_fifo_data3 <= S_data_fifo_data0[31:0];
        else if(S_data_fifo1_read_en_dff)
            S_data_fifo_data3 <= S_data_fifo_data1[31:0];
    end


    assign  O_qec_data_out_i = S_data_fifo_data3[15: 0];   
    assign  O_qec_data_out_q = S_data_fifo_data3[31:16];   
    //FIFO_50 FIFO_50_U2 (
    //    .rst               (!I_reset_n                     ),
    //    .wr_clk            (I_qec_clk                      ),
    //    .rd_clk            (I_bbp_clk                      ),
    //    .din               ({18'b0,4'b0,I_qec_data_in_q[15:4],4'b0,I_qec_data_in_i[15:4]}),
    //    .wr_en             (1'b1                           ),
    //    .rd_en             (S_data_fifo_read_en & S_data_qec_fifo_read_begin),
    //    .dout              (S_data_qec_fifo_data           ),
    //    .full              (                               ),
    //    .empty             (S_data_qec_fifo_empty          ),
    //    .rd_data_count     (S_rd_data_qec_count            ),
    //    .wr_data_count     (S_wr_data_qec_count            )
    //);
    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_data_qec_fifo_read_begin <= 1'b0;
        else if(S_rd_data_qec_count >= 8'd20)
            S_data_qec_fifo_read_begin <= 1'b1;
        else
            S_data_qec_fifo_read_begin <= S_data_qec_fifo_read_begin;
    end

    //assign    S_data_fifo_data  = I_dac_control[3] ? S_data_qec_fifo_data[31:0] : S_data_fifo_data3;
    always@(posedge I_bbp_clk or negedge I_reset_n)    //优化时序，因素
    begin
        if(!I_reset_n)
            S_data_fifo_data <= 32'b0;
        else if(I_dac_control[3])
            S_data_fifo_data <= S_data_qec_fifo_data[31:0];
        else if(I_source_sel & (I_dac_control[1:0] == 2'b11))
            S_data_fifo_data <= S_data_fifo_data2;
        else if(S_data_fifo0_read_en_dff)
            S_data_fifo_data <= S_data_fifo_data0[31:0];
        else if(S_data_fifo1_read_en_dff)
            S_data_fifo_data <= S_data_fifo_data1[31:0];
    end
    //===============来自TX的数据=======================================================================
    //===============来自TX的数据=======================================================================
    //===============来自TX的数据=======================================================================




    //=================选择输出数据 BBP接口模式处理=====================================================================
    //=================选择输出数据 BBP接口模式处理=====================================================================
    //=================选择输出数据 BBP接口模式处理=====================================================================
reg              r_TX_FRAME_EN  ;
reg    [11:0]    S_P1_DATA12 ;     
reg    [23:0]    S_P1_DATA24 ;   
reg    [23:0]    S_P1_DATA24_DFF ;       
reg              S_P1_FRAME  ;
wire             S_BBP_MODE589ABC  ;
reg    [2:0]     S_data_fifo_data_en ;    
        wire             s_FB_CLK_EN  ;
wire             s_TX_FRAME_EN  ;
           
    initial r_TX_FRAME_EN = 0 ;
    always@(posedge I_bbp_clk )
    begin
        if(S_read_cycle[1:0] == 2'd2)
            r_TX_FRAME_EN <= s_TX_FRAME_EN ;
    end
     
generate
if((CMOS_LVDS <= 1) || (CMOS_LVDS == 4))
begin : CMOS_0125A_67_BC
    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_P1_DATA12 <= 12'b0;
        else if((S_BBP_MODE == 4'b000) | (S_BBP_MODE == 4'b001))
            S_P1_DATA12 <= S_read_cycle[0] ? S_data_fifo_data[11:0] : S_data_fifo_data[27:16];
        else if(S_BBP_MODE == 4'b010)
            case(S_read_cycle[1:0])
            2'b11  :  S_P1_DATA12 <= S_dac_chan_sel[0] ? S_data_fifo_data[11:0]  : 12'b0;  //RF1_I
            2'b00  :  S_P1_DATA12 <= S_dac_chan_sel[0] ? S_data_fifo_data[27:16] : 12'b0;  //RF1_Q
            2'b01  :  S_P1_DATA12 <= S_dac_chan_sel[1] ? S_data_fifo_data[11:0]  : 12'b0;  //RF2_I
            2'b10  :  S_P1_DATA12 <= S_dac_chan_sel[1] ? S_data_fifo_data[27:16] : 12'b0;  //RF2_Q
            default:  S_P1_DATA12 <= 12'b0;
            endcase
        else
            S_P1_DATA12 <= S_P1_DATA12;
    end
    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_P1_DATA24 <= 24'b0;
        else if((S_BBP_MODE == 4'b101) | (S_BBP_MODE == 4'b110) | (S_BBP_MODE == 4'b111) | (S_BBP_MODE == 4'b1011))
            S_P1_DATA24 <= {S_data_fifo_data[27:16],S_data_fifo_data[11:0]};
        else if((S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1100))
            case(S_read_cycle[0])
            1'b1   :  S_P1_DATA24 <= S_dac_chan_sel[0] ? {S_data_fifo_data[27:16],S_data_fifo_data[11:0]} : 24'b0;
            1'b0   :  S_P1_DATA24 <= S_dac_chan_sel[1] ? {S_data_fifo_data[27:16],S_data_fifo_data[11:0]} : 24'b0;
            default:  S_P1_DATA24 <= 24'b0;
            endcase
        else
            S_P1_DATA24 <= S_P1_DATA24;
    end

    always@(posedge I_bbp_clk ) begin
        S_P1_DATA24_DFF <= S_P1_DATA24 ;
    end
    
    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_P1_FRAME <= 1'b0;
        else if(~r_TX_FRAME_EN)
            S_P1_FRAME <= 1'b0;
        //else if((S_BBP_MODE == 4'b000) | (S_BBP_MODE == 4'b001))//没有和读FIFO数据对齐，所以第一个FRAME的数据会是0 
        else if(((S_BBP_MODE == 4'b000) | (S_BBP_MODE == 4'b001)) & (S_data_fifo_data_en[1]))
            S_P1_FRAME <= S_read_cycle[0];
        //else if(S_BBP_MODE == 4'b010)//复位之后FRAME 为常高直至可以读FIFO，且第一个数据会是0       
        else if((S_BBP_MODE == 4'b010) & (S_data_fifo_data_en[1]|(S_data_fifo_data_en[2])))        
            S_P1_FRAME <= (S_read_cycle[1] == S_read_cycle[0]);
        //else if((S_BBP_MODE == 4'b101) | (S_BBP_MODE == 4'b110) | (S_BBP_MODE == 4'b111))//复位之后一直发FRAME，即使没有读FIFO
        else if(((S_BBP_MODE == 4'b101) | (S_BBP_MODE == 4'b110) | (S_BBP_MODE == 4'b111) | (S_BBP_MODE == 4'b1011)) & (S_data_fifo_data_en[1]))
            S_P1_FRAME <= 1'b1;
        else if(((S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1100)) & (S_data_fifo_data_en[1]))
            S_P1_FRAME <= S_read_cycle[0];
        else
            S_P1_FRAME <= 1'b0;
    end
    //assign  O_P1_DATA12_1 = S_P1_DATA12;
    //assign  O_P1_DATA24   = S_P1_DATA24;
    assign  O_P1_DATA24   = S_P1_DATA24_DFF;
    assign  O_P1_FRAME_1  = S_P1_FRAME ;

    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            O_ensm_pin_control <= 2'b0;
        else if(!I_TDD_Control[0])
            O_ensm_pin_control <= 2'b0;
        else
            //O_ensm_pin_control <= S_data_fifo_data[31:30];
            O_ensm_pin_control <= S_data_fifo_data2[31:30];
    end
    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            O_P1_DATA12_1 <= 12'b0;
        else
            O_P1_DATA12_1 <= S_P1_DATA12;
    end
end
else// if(CMOS_LVDS == 2)
begin : LVDS_3489
    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_P1_DATA24 <= 24'b0;
        else if(S_BBP_MODE == 4'b011)
            case(S_read_cycle[0])
            1'b1   :  S_P1_DATA24 <= {6'd0,S_data_fifo_data[27:22],6'd0,S_data_fifo_data[11: 6]};
            1'b0   :  S_P1_DATA24 <= {6'd0,S_data_fifo_data[21:16],6'd0,S_data_fifo_data[ 5: 0]};
            default:  S_P1_DATA24 <= 24'b0;
            endcase
        else if(S_BBP_MODE == 4'b100)
            case(S_read_cycle[1:0])
            2'b11  :  S_P1_DATA24 <= S_dac_chan_sel[0] ? {6'd0,S_data_fifo_data[27:22],6'd0,S_data_fifo_data[11: 6]} : 24'b0;
            2'b00  :  S_P1_DATA24 <= S_dac_chan_sel[0] ? {6'd0,S_data_fifo_data[21:16],6'd0,S_data_fifo_data[ 5: 0]} : 24'b0;
            2'b01  :  S_P1_DATA24 <= S_dac_chan_sel[1] ? {6'd0,S_data_fifo_data[27:22],6'd0,S_data_fifo_data[11: 6]} : 24'b0;
            2'b10  :  S_P1_DATA24 <= S_dac_chan_sel[1] ? {6'd0,S_data_fifo_data[21:16],6'd0,S_data_fifo_data[ 5: 0]} : 24'b0;
            default:  S_P1_DATA24 <= 24'b0;
            endcase
        else if(S_BBP_MODE == 4'b1000)
            S_P1_DATA24 <= {S_data_fifo_data[27:16],S_data_fifo_data[11:0]};
        else if(S_BBP_MODE == 4'b1001)
            case(S_read_cycle[0])
            1'b1   :  S_P1_DATA24 <= S_dac_chan_sel[0] ? {S_data_fifo_data[27:16],S_data_fifo_data[11:0]} : 24'b0;
            1'b0   :  S_P1_DATA24 <= S_dac_chan_sel[1] ? {S_data_fifo_data[27:16],S_data_fifo_data[11:0]} : 24'b0;
            default:  S_P1_DATA24 <= 24'b0;
            endcase
        else
            S_P1_DATA24 <= S_P1_DATA24;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            S_P1_FRAME <= 1'b0;
        else if(~r_TX_FRAME_EN)
            S_P1_FRAME <= 1'b0;
        //else if(S_BBP_MODE == 4'b011)//没有和读FIFO数据对齐，所以第一个FRAME的数据会是0       
        else if((S_BBP_MODE == 4'b011) & (S_data_fifo_data_en[1]))
            S_P1_FRAME <= S_read_cycle[0];
        //else if(S_BBP_MODE == 4'b100)//复位之后FRAME 为常高直至可以读FIFO，且第一个数据会是0   
        else if((S_BBP_MODE == 4'b100) & (S_data_fifo_data_en[1]|(S_data_fifo_data_en[2])))
            S_P1_FRAME <= (S_read_cycle[1] == S_read_cycle[0]);
        else if((S_BBP_MODE == 4'b1000) & (S_data_fifo_data_en[1]))
            S_P1_FRAME <= 1'b1;
        else if((S_BBP_MODE == 4'b1001) & (S_data_fifo_data_en[1]))
            S_P1_FRAME <= S_read_cycle[0];
        else
            S_P1_FRAME <= 1'b0;
    end

    always@(posedge I_bbp_clk or negedge I_reset_n)
    begin
        if(!I_reset_n)
            O_ensm_pin_control <= 2'b0;
        else if(!I_TDD_Control[0])
            O_ensm_pin_control <= 2'b0;
        else
            //O_ensm_pin_control <= S_data_fifo_data[31:30];
            O_ensm_pin_control <= S_data_fifo_data2[31:30];
    end
end
endgenerate
    //=================选择输出数据 BBP接口模式处理=====================================================================
    //=================选择输出数据 BBP接口模式处理=====================================================================
    //=================选择输出数据 BBP接口模式处理=====================================================================
    assign  O_wr_data_count  = S_wr_data_count;
    assign  S_BBP_MODE589ABC  = (S_BBP_MODE == 4'b101) | (S_BBP_MODE == 4'b1000) | (S_BBP_MODE == 4'b1001) | (S_BBP_MODE == 4'b1010) | (S_BBP_MODE == 4'b1011) | (S_BBP_MODE == 4'b1100);


   // xpm_cdc_single: Single-bit Synchronizer
   // Xilinx Parameterized Macro, version 2018.3
`ifdef ANLOGIC_DR1 

    cdc_level_sync #(.DEST_SYNC_FF(4), .SRC_INPUT_REG(1)) u_fb_clk_en (
        .src_clk (I_sys_clk),
        .src_rst (!I_reset_n),      // 你这里如果是低有效复位就取反
        .src_in  (I_FB_CLK_EN),
    
        .dest_clk(I_bbp_clk),
        .dest_rst(!I_reset_n),
        .dest_out(s_FB_CLK_EN)
    );
    
    cdc_level_sync #(.DEST_SYNC_FF(4), .SRC_INPUT_REG(1)) u_tx_frame_en (
        .src_clk (I_sys_clk),
        .src_rst (!I_reset_n),
        .src_in  (I_TX_FRAME_EN),
    
        .dest_clk(I_bbp_clk),
        .dest_rst(!I_reset_n),
        .dest_out(s_TX_FRAME_EN)
    );

`else
   xpm_cdc_single #(
      .DEST_SYNC_FF(4),   // DECIMAL; range: 2-10
      .INIT_SYNC_FF(0),   // DECIMAL; 0=disable simulation init values, 1=enable simulation init values
      .SIM_ASSERT_CHK(0), // DECIMAL; 0=disable simulation messages, 1=enable simulation messages
      .SRC_INPUT_REG(1)   // DECIMAL; 0=do not register input, 1=register input
   )
   xpm_cdc_single_FB_CLK_EN (
      .dest_out(s_FB_CLK_EN), // 1-bit output: src_in synchronized to the destination clock domain. This output is
                           // registered.

      .dest_clk(I_bbp_clk), // 1-bit input: Clock signal for the destination clock domain.
      .src_clk(I_sys_clk),   // 1-bit input: optional; required when SRC_INPUT_REG = 1
      .src_in(I_FB_CLK_EN)      // 1-bit input: Input signal to be synchronized to dest_clk domain.
   );

   // End of xpm_cdc_single_inst instantiation
	
   // xpm_cdc_single: Single-bit Synchronizer
   // Xilinx Parameterized Macro, version 2018.3

   xpm_cdc_single #(
      .DEST_SYNC_FF(4),   // DECIMAL; range: 2-10
      .INIT_SYNC_FF(0),   // DECIMAL; 0=disable simulation init values, 1=enable simulation init values
      .SIM_ASSERT_CHK(0), // DECIMAL; 0=disable simulation messages, 1=enable simulation messages
      .SRC_INPUT_REG(1)   // DECIMAL; 0=do not register input, 1=register input
   )
   xpm_cdc_single_TX_FRAME_EN (
      .dest_out(s_TX_FRAME_EN), // 1-bit output: src_in synchronized to the destination clock domain. This output is
                           // registered.

      .dest_clk(I_bbp_clk), // 1-bit input: Clock signal for the destination clock domain.
      .src_clk(I_sys_clk),   // 1-bit input: optional; required when SRC_INPUT_REG = 1
      .src_in(I_TX_FRAME_EN)      // 1-bit input: Input signal to be synchronized to dest_clk domain.
   );
`endif
   // End of xpm_cdc_single_inst instantiation
/*
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D5_P (
        .Q                   (O_P1_DATA12[11]   ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[11] : S_P1_DATA12[11]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[23] : S_P1_DATA12[11]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D5_N (
        .Q                   (O_P1_DATA12[10]   ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[10] : S_P1_DATA12[10]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[22] : S_P1_DATA12[10]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D4_P (
        .Q                   (O_P1_DATA12[9]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 9] : S_P1_DATA12[9]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[21] : S_P1_DATA12[9]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D4_N (
        .Q                   (O_P1_DATA12[8]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 8] : S_P1_DATA12[8]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[20] : S_P1_DATA12[8]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D3_P (
        .Q                   (O_P1_DATA12[7]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 7] : S_P1_DATA12[7]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[19] : S_P1_DATA12[7]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D3_N (
        .Q                   (O_P1_DATA12[6]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 6] : S_P1_DATA12[6]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[18] : S_P1_DATA12[6]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
*/

generate
if((CMOS_LVDS == 0) || (CMOS_LVDS == 4))
begin : CMOS_0125A_BC_1
    
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D5_P (
        .Q                   (O_P1_DATA12[11]   ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[11] : S_P1_DATA12[11]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[23] : S_P1_DATA12[11]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D5_N (
        .Q                   (O_P1_DATA12[10]   ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[10] : S_P1_DATA12[10]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[22] : S_P1_DATA12[10]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D4_P (
        .Q                   (O_P1_DATA12[9]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 9] : S_P1_DATA12[9]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[21] : S_P1_DATA12[9]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D4_N (
        .Q                   (O_P1_DATA12[8]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 8] : S_P1_DATA12[8]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[20] : S_P1_DATA12[8]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D3_P (
        .Q                   (O_P1_DATA12[7]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 7] : S_P1_DATA12[7]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[19] : S_P1_DATA12[7]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D3_N (
        .Q                   (O_P1_DATA12[6]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 6] : S_P1_DATA12[6]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[18] : S_P1_DATA12[6]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D2_P (
        .Q                   (O_P1_DATA12[5]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[ 5] :  S_P1_DATA12[5]),   
        .D2                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[17] :  S_P1_DATA12[5]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D2_N (
        .Q                   (O_P1_DATA12[4]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[ 4] : S_P1_DATA12[4]),   
        .D2                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[16] : S_P1_DATA12[4]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D1_P (
        .Q                   (O_P1_DATA12[3]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[ 3] : S_P1_DATA12[3]),   
        .D2                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[15] : S_P1_DATA12[3]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D1_N (
        .Q                   (O_P1_DATA12[2]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[ 2] : S_P1_DATA12[2]),   
        .D2                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[14] : S_P1_DATA12[2]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D0_P (
        .Q                   (O_P1_DATA12[1]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[ 1] : S_P1_DATA12[1]),   
        .D2                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[13] : S_P1_DATA12[1]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D0_N (
        .Q                   (O_P1_DATA12[0]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[ 0] : S_P1_DATA12[0]),   
        .D2                  ((S_BBP_MODE >= 4'b101) ? S_P1_DATA24[12] : S_P1_DATA12[0]),    
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_FRAME_P (
        .Q                   (O_P1_FRAME        ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (S_P1_FRAME ),   
        .D2                  (((S_BBP_MODE == 4'b101)|(S_BBP_MODE == 4'b1011)) ? 1'b0 : S_P1_FRAME ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );

    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_CLK_P (
        .Q                   (O_TX_CLK          ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (1'b1 & s_FB_CLK_EN),   
        .D2                  (1'b0 & s_FB_CLK_EN),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
end
else if(CMOS_LVDS == 1)
begin : CMOS_67_1
`ifdef ANLOGIC_DR1 
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D5_P (
        .q(O_P1_DATA12[11]),
        .d1((S_BBP_MODE589ABC) ? S_P1_DATA24[23] : S_P1_DATA12[11]),
        .d0((S_BBP_MODE589ABC) ? S_P1_DATA24[11] : S_P1_DATA12[11]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D5_N (
        .q(O_P1_DATA12[10]),
        .d0((S_BBP_MODE589ABC) ? S_P1_DATA24[10] : S_P1_DATA12[10]),
        .d1((S_BBP_MODE589ABC) ? S_P1_DATA24[22] : S_P1_DATA12[10]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D4_P (
        .q(O_P1_DATA12[9]),
        .d0((S_BBP_MODE589ABC) ? S_P1_DATA24[ 9] : S_P1_DATA12[9]),
        .d1((S_BBP_MODE589ABC) ? S_P1_DATA24[21] : S_P1_DATA12[9]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D4_N (
        .q(O_P1_DATA12[8]),
        .d0((S_BBP_MODE589ABC) ? S_P1_DATA24[10] : S_P1_DATA12[10]),
        .d1((S_BBP_MODE589ABC) ? S_P1_DATA24[22] : S_P1_DATA12[10]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D3_P (
        .q(O_P1_DATA12[7] ),
        .d0((S_BBP_MODE589ABC) ? S_P1_DATA24[ 7] : S_P1_DATA12[7]),
        .d1((S_BBP_MODE589ABC) ? S_P1_DATA24[19] : S_P1_DATA12[7]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D3_N (
        .q(O_P1_DATA12[6]),
        .d0((S_BBP_MODE589ABC) ? S_P1_DATA24[ 6] : S_P1_DATA12[6]),
        .d1((S_BBP_MODE589ABC) ? S_P1_DATA24[18] : S_P1_DATA12[6]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D2_P (
        .q(O_P1_DATA12[5] ),
        .d0(S_P1_DATA12[5]),
        .d1(S_P1_DATA12[5]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D2_N (
        .q(O_P1_DATA12[4]),
        .d0(S_P1_DATA12[4]),
        .d1(S_P1_DATA12[4]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D1_P (
        .q(O_P1_DATA12[3] ),
        .d0(S_P1_DATA12[3]),
        .d1(S_P1_DATA12[3]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D1_N (
        .q(O_P1_DATA12[2] ),
        .d0(S_P1_DATA12[2]),
        .d1(S_P1_DATA12[2]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D0_P (
        .q(O_P1_DATA12[1] ),
        .d0(S_P1_DATA12[1]),
        .d1(S_P1_DATA12[1]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D0_N (
        .q(O_P1_DATA12[0] ),
        .d0(S_P1_DATA12[0]),
        .d1(S_P1_DATA12[0]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_FRAME_P (
        .q(O_P1_FRAME ),
        .d0(S_P1_FRAME),
        .d1(1'b0  ),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_CLK_P (
        .q(O_TX_CLK ),
        .d0(1'b1 & s_FB_CLK_EN),
        .d1(1'b0 & s_FB_CLK_EN  ),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );
`else        
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D5_P (
        .Q                   (O_P1_DATA12[11]   ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[11] : S_P1_DATA12[11]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[23] : S_P1_DATA12[11]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D5_N (
        .Q                   (O_P1_DATA12[10]   ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[10] : S_P1_DATA12[10]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[22] : S_P1_DATA12[10]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D4_P (
        .Q                   (O_P1_DATA12[9]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 9] : S_P1_DATA12[9]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[21] : S_P1_DATA12[9]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D4_N (
        .Q                   (O_P1_DATA12[8]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 8] : S_P1_DATA12[8]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[20] : S_P1_DATA12[8]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D3_P (
        .Q                   (O_P1_DATA12[7]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 7] : S_P1_DATA12[7]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[19] : S_P1_DATA12[7]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D3_N (
        .Q                   (O_P1_DATA12[6]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[ 6] : S_P1_DATA12[6]),   
        .D2                  ((S_BBP_MODE589ABC) ? S_P1_DATA24[18] : S_P1_DATA12[6]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D2_P (
        .Q                   (O_P1_DATA12[5]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (S_P1_DATA12[5]),   
        .D2                  (S_P1_DATA12[5]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D2_N (
        .Q                   (O_P1_DATA12[4]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (S_P1_DATA12[4]),   
        .D2                  (S_P1_DATA12[4]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D1_P (
        .Q                   (O_P1_DATA12[3]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (S_P1_DATA12[3]),   
        .D2                  (S_P1_DATA12[3]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D1_N (
        .Q                   (O_P1_DATA12[2]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (S_P1_DATA12[2]),   
        .D2                  (S_P1_DATA12[2]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D0_P (
        .Q                   (O_P1_DATA12[1]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (S_P1_DATA12[1]),   
        .D2                  (S_P1_DATA12[1]),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D0_N (
        .Q                   (O_P1_DATA12[0]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (S_P1_DATA12[0]),   
        .D2                  (S_P1_DATA12[0]),    
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_FRAME_P (
        .Q                   (O_P1_FRAME        ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (S_P1_FRAME ),   
        .D2                  (1'b0              ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );

    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_CLK_P (
        .Q                   (O_TX_CLK          ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (1'b1 & s_FB_CLK_EN),   
        .D2                  (1'b0 & s_FB_CLK_EN),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
`endif
end
else// if(CMOS_LVDS == 2)
begin  : LVDS_3489_1
`ifdef ANLOGIC_DR1 


    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D5_P (
        .q  (O_P1_DATA12[11]),
        .d0 (swap_port_sel ? S_P1_DATA24[ 5] : S_P1_DATA24[11]),
        .d1 (swap_port_sel ? S_P1_DATA24[17] : S_P1_DATA24[23]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D5_N (
        .q  (O_P1_DATA12[10]),
        .d0 (swap_port_sel ? S_P1_DATA24[ 4] : S_P1_DATA24[10]),
        .d1 (swap_port_sel ? S_P1_DATA24[16] : S_P1_DATA24[22]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D4_P (
        .q  (O_P1_DATA12[9]),
        .d0 (swap_port_sel ? S_P1_DATA24[ 3] : S_P1_DATA24[ 9]),
        .d1 (swap_port_sel ? S_P1_DATA24[15] : S_P1_DATA24[21]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D4_N (
        .q  (O_P1_DATA12[8]),
        .d0 (swap_port_sel ? S_P1_DATA24[ 2] : S_P1_DATA24[ 8]),
        .d1 (swap_port_sel ? S_P1_DATA24[14] : S_P1_DATA24[20]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D3_P (
        .q  (O_P1_DATA12[7]),
        .d0 (swap_port_sel ? S_P1_DATA24[ 1] : S_P1_DATA24[ 7]),
        .d1 (swap_port_sel ? S_P1_DATA24[13] : S_P1_DATA24[19]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D3_N (
        .q  (O_P1_DATA12[6]),
        .d0 (swap_port_sel ? S_P1_DATA24[ 0] : S_P1_DATA24[ 6]),
        .d1 (swap_port_sel ? S_P1_DATA24[12] : S_P1_DATA24[18]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D2_P (
        .q  (O_P1_DATA12[5]),
        .d0 (swap_port_sel ? S_P1_DATA24[11] : S_P1_DATA24[ 5]),
        .d1 (swap_port_sel ? S_P1_DATA24[23] : S_P1_DATA24[17]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D2_N (
        .q  (O_P1_DATA12[4]),
        .d0 (swap_port_sel ? S_P1_DATA24[10] : S_P1_DATA24[ 4]),
        .d1 (swap_port_sel ? S_P1_DATA24[22] : S_P1_DATA24[16]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D1_P (
        .q  (O_P1_DATA12[3]),
        .d0 (swap_port_sel ? S_P1_DATA24[ 9] : S_P1_DATA24[ 3]),
        .d1 (swap_port_sel ? S_P1_DATA24[21] : S_P1_DATA24[15]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D1_N (
        .q  (O_P1_DATA12[2]),
        .d0 (swap_port_sel ? S_P1_DATA24[ 8] : S_P1_DATA24[ 2]),
        .d1 (swap_port_sel ? S_P1_DATA24[20] : S_P1_DATA24[14]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D0_P (
        .q  (O_P1_DATA12[1]),
        .d0 (swap_port_sel ? S_P1_DATA24[ 7] : S_P1_DATA24[ 1]),
        .d1 (swap_port_sel ? S_P1_DATA24[19] : S_P1_DATA24[13]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_D0_N (
        .q  (O_P1_DATA12[0]),
        .d0 (swap_port_sel ? S_P1_DATA24[ 6] : S_P1_DATA24[ 0]),
        .d1 (swap_port_sel ? S_P1_DATA24[18] : S_P1_DATA24[12]),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_FRAME_P (
        .q  (O_P1_FRAME),
        .d0 (S_P1_FRAME),
        .d1 ((S_BBP_MODE == 4'b1000) ? 1'b0 : S_P1_FRAME),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );

    DR1_LOGIC_ODDR #(
        .ASYNCRST("ENABLE")
    ) ODDR_TX_CLK_P (
        .q  (O_TX_CLK),
        .d0 (1'b1 & s_FB_CLK_EN),
        .d1 (1'b0 & s_FB_CLK_EN),
        .clk(I_bbp_clk),
        .rst(~I_reset_n)
    );


`else

//new add start
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D5_P (
        .Q                   (O_P1_DATA12[11]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[ 5]  : S_P1_DATA24[11]  ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[17]  : S_P1_DATA24[23]  ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D5_N (
        .Q                   (O_P1_DATA12[10]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[ 4]  : S_P1_DATA24[10]  ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[16]  : S_P1_DATA24[22]  ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D4_P (
        .Q                   (O_P1_DATA12[9]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[ 3]  : S_P1_DATA24[ 9]  ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[15]  : S_P1_DATA24[21]  ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D4_N (
        .Q                   (O_P1_DATA12[8]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[ 2]  : S_P1_DATA24[ 8]  ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[14]  : S_P1_DATA24[20]  ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D3_P (
        .Q                   (O_P1_DATA12[7]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[ 1]  : S_P1_DATA24[ 7]  ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[13]  : S_P1_DATA24[19]  ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D3_N (
        .Q                   (O_P1_DATA12[6]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[ 0] : S_P1_DATA24[ 6]   ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[12] : S_P1_DATA24[18]   ),    
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
//new add end
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D2_P (
        .Q                   (O_P1_DATA12[5]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[11] : S_P1_DATA24[ 5]   ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[23] : S_P1_DATA24[17]   ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D2_N (
        .Q                   (O_P1_DATA12[4]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[10] : S_P1_DATA24[ 4]   ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[22] : S_P1_DATA24[16]   ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D1_P (
        .Q                   (O_P1_DATA12[3]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[ 9] : S_P1_DATA24[ 3]   ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[21] : S_P1_DATA24[15]   ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D1_N (
        .Q                   (O_P1_DATA12[2]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[ 8] : S_P1_DATA24[ 2]   ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[20] : S_P1_DATA24[14]   ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D0_P (
        .Q                   (O_P1_DATA12[1]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[ 7] : S_P1_DATA24[ 1]   ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[19] : S_P1_DATA24[13]   ),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_D0_N (
        .Q                   (O_P1_DATA12[0]    ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (swap_port_sel ? S_P1_DATA24[ 6] : S_P1_DATA24[ 0]   ),   
        .D2                  (swap_port_sel ? S_P1_DATA24[18] : S_P1_DATA24[12]   ),    
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_FRAME_P (
        .Q                   (O_P1_FRAME        ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (S_P1_FRAME ),   
        .D2                  ((S_BBP_MODE == 4'b1000) ? 1'b0 : S_P1_FRAME ),  
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );

    ODDR #(
        .DDR_CLK_EDGE        ("SAME_EDGE"       ),  
        .INIT                (1'b0              ),    
        .SRTYPE              ("SYNC"            ) 
    ) ODDR_TX_CLK_P (
        .Q                   (O_TX_CLK          ),   
        .C                   (I_bbp_clk         ),   
        .CE                  (1'b1              ),   
        .D1                  (1'b1 & s_FB_CLK_EN),   
        .D2                  (1'b0 & s_FB_CLK_EN),   
        .R                   (~I_reset_n        ),   
        .S                   (1'b0              )    
    );
`endif
end
endgenerate




    //============================DDR TO FPGA CHECK DATA============================
    //============================DDR TO FPGA CHECK DATA============================
    //============================DDR TO FPGA CHECK DATA============================
    // reg  [1:0]   S_data_fifo_data_en ;
     reg  [21:0]  S_data_gen_data     ;
     reg  [31:0]  S_data_check_counter;
    always@(posedge I_bbp_clk or negedge I_reset_n)    
    begin
        if(!I_reset_n)
            S_data_fifo_data_en <= 3'b0;
        else
            S_data_fifo_data_en <= {S_data_fifo_data_en[1:0],S_data_fifo_read_en};
    end

    //always@(posedge I_bbp_clk or negedge I_reset_n)    
    //begin
    //    if(!I_reset_n)
    //        S_data_gen_data <= 22'b0;
    //    else if(I_prbs_start & S_data_fifo_data_en[1])
    //        S_data_gen_data <= S_data_fifo_data[21:0] + 22'b1;
    //    else if(S_data_fifo_data_en[1])
    //        S_data_gen_data <= S_data_gen_data + 22'b1;
    //    else
    //        S_data_gen_data <= S_data_gen_data;
    //end
    //
    //always@(posedge I_bbp_clk or negedge I_reset_n)    
    //begin
    //    if(!I_reset_n)
    //        S_data_check_counter <= 32'b0;
    //    else if(I_prbs_start)
    //        S_data_check_counter <= 32'b0;
    //    else if(S_data_fifo_data_en[1] & (S_data_gen_data != S_data_fifo_data[21:0]))
    //        S_data_check_counter <= S_data_check_counter + 32'b1;
    //    else
    //        S_data_check_counter <= S_data_check_counter;
    //end
    //
    //assign  O_prbs_error_counter1 = S_data_check_counter;
    //============================DDR TO FPGA CHECK DATA============================
    //============================DDR TO FPGA CHECK DATA============================
    //============================DDR TO FPGA CHECK DATA============================

endmodule
