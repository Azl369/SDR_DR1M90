

module ERAME_Interface(

        input                I_sys_clk         ,

        input                I_sys_clk1        ,

        input                I_reset_n         ,



        input                I_MM_wr_pulse     ,

        input                I_MM_rd_pulse     ,

        input      [31:0]    I_MM_address      ,

        input      [31:0]    I_MM_write_data   ,

        output     [31:0]    O_MM_read_data1   ,

        output     [31:0]    O_MM_read_data2   ,



        input     [1:0]      I_rxdata2txbuff_en,

        input                I_trig_restart    ,

        input     [31:0]     I_tx_bram_throd   ,

        input     [15:0]     I_adc_data_i      ,

        input     [15:0]     I_adc_data_q      ,

        input                I_adc_data_en     ,

        input     [15:0]     I_data_out_i      ,

        input     [15:0]     I_data_out_q      ,

        input                I_data_out_en     ,



        input                I_dac_ready       ,

        output    [15:0]     O_dac_data_i      ,

        output    [15:0]     O_dac_data_q      ,

        output   reg         O_dac_data_en

    );





    wire                 S_address_select1             ;

    wire                 S_address_select2             ;

    // Avalon GP mapped windows:
    // RX_ERAM: 0x8010_0000 ~ 0x8010_FFFF
    // TX_ERAM: 0x8020_0000 ~ 0x803F_FFFF
    assign               S_address_select1 = I_MM_address[31:16] == 16'h8010 ;  //RX_ERAM

    assign               S_address_select2 = I_MM_address[31:21] == 11'b1000_0000_001       ;  //TX_ERAM



    reg                  S_rx_write_finish            ;

    reg                  S_rx_write_en                ;

    reg         [13:0]   S_rx_write_address           ;

    reg         [31:0]   S_rx_write_data              ;



    wire        [31:0]   S_adc_data_out_iq            ;

    reg                  S_rx_write_sel               ;

    reg         [18:0]   S_tx_write_address           ;

    reg         [18:0]   S_tx_write_address_dly       ;

    reg         [31:0]   S_tx_write_data              ;

    reg                  S_tx_write_en                ;

    reg                  S_tx_write_finish            ;



    wire        [31:0]   S_tx_data_out_1              ;

    wire        [31:0]   S_tx_data_out_2              ;

    wire        [31:0]   S_tx_data_out                ;

    wire        [31:0]   S_MM_read_data2_1            ;

    wire        [31:0]   S_MM_read_data2_2            ;





    wire       [31:0]    S_MM_read_data1              ;

    wire       [31:0]    S_MM_read_data2              ;

    wire       [31:0]    S_MM_read_data3              ;



    reg                  S_start_flag                 ;

    reg                  S_run_flag                   ;

    reg        [13:0]    S_run_counter                ;

    reg        [2 :0]    S_start_flag_dly             ;

    reg        [16:0]    S_start_counter              ;

    reg        [15:0]    S_fft_in_data                ;



    //================================ADC BRAM CONTROL==================================================

    //================================ADC BRAM CONTROL==================================================

    //================================ADC BRAM CONTROL==================================================

    always @(posedge I_sys_clk1 or negedge I_reset_n) begin

        if(~I_reset_n)

            S_rx_write_address <= 14'h0;

        else if(I_trig_restart)

            S_rx_write_address <= 14'h0;

        else if(S_rx_write_en)

            S_rx_write_address <= S_rx_write_address + 14'b1;

        else

            S_rx_write_address <= S_rx_write_address;

    end



    always @(posedge I_sys_clk1 or negedge I_reset_n) begin

        if(~I_reset_n)

            S_rx_write_finish <= 1'h0;

        else if(I_trig_restart)

            S_rx_write_finish <= 1'h1;

        else if(S_rx_write_en & (S_rx_write_address == 14'h3FFF))

            S_rx_write_finish <= 1'h0;

        else

            S_rx_write_finish <= S_rx_write_finish;

    end





    always @(posedge I_sys_clk1 or negedge I_reset_n) begin

        if(~I_reset_n)

            S_rx_write_en <= 1'b0;

        else if(I_trig_restart)

            S_rx_write_en <= 1'b0;

        else if(I_adc_data_en)

            S_rx_write_en <= 1'b1;

        else

            S_rx_write_en <= 1'b0;

    end



    always @(posedge I_sys_clk1 or negedge I_reset_n) begin

        if(~I_reset_n)

            S_rx_write_data  <= 32'b0;

        else if(I_trig_restart)

            S_rx_write_data  <= 32'b0;

        else if(I_adc_data_en)

            S_rx_write_data  <= {I_adc_data_q,I_adc_data_i};

        else

            S_rx_write_data  <= S_rx_write_data ;

    end



    //    RX_BRAM RX_BRAM_U1 (

    //                .clka                    (I_sys_clk1             ),

    //                .wea                     (S_rx_write_en & S_rx_write_finish),

    //                .addra                   (S_rx_write_address[13:0]),

    //                .dina                    (S_rx_write_data        ),

    //                .douta                   (S_adc_data_out_iq      ),

    //                .clkb                    (I_sys_clk              ),

    //                .web                     (I_MM_wr_pulse & S_address_select1),

    //                .addrb                   (I_MM_address[15:2]     ),

    //                .dinb                    (I_MM_write_data        ),

    //                .doutb                   (O_MM_read_data1        )

    //            );

    RX_ERAM RX_ERAM_u1
            (
                .doa                                (S_adc_data_out_iq),
                .dia                                (S_rx_write_data),
                .addra                              (S_rx_write_address[13:0]),
                .wea                                (S_rx_write_en & S_rx_write_finish),
                .clka                               (I_sys_clk1),
                .dob                                (O_MM_read_data1),
                .addrb                              (I_MM_address[15:2]),
                .clkb                               (I_sys_clk),
                .dib                                (I_MM_write_data),
                .web                                (I_MM_wr_pulse & S_address_select1)
            );

    //================================ADC BRAM CONTROL==================================================

    //================================ADC BRAM CONTROL==================================================

    //================================ADC BRAM CONTROL==================================================















    //================================DAC BRAM CONTROL==================================================

    //================================DAC BRAM CONTROL==================================================

    //================================DAC BRAM CONTROL==================================================

    always @(posedge I_sys_clk1 or negedge I_reset_n) begin

        if(~I_reset_n)

            S_tx_write_address <= 19'b0;

        else if(I_rxdata2txbuff_en[0])

            if(I_trig_restart)

                //S_tx_write_address <= 19'd393200;

                S_tx_write_address <= 19'd0;

            else if(S_tx_write_en)

                S_tx_write_address <= S_tx_write_address + 1'b1;

            else

                S_tx_write_address <= S_tx_write_address;

        else if(I_dac_ready)

            if(S_tx_write_address == (I_tx_bram_throd[18:0] - 19'd1))

                S_tx_write_address <= 19'b0;

            else

                S_tx_write_address <= S_tx_write_address + 1'b1;

        else

            S_tx_write_address <= S_tx_write_address;

    end





    always @(posedge I_sys_clk1 or negedge I_reset_n) begin

        if(~I_reset_n)

            S_tx_write_address_dly <= 19'b0;

        else

            S_tx_write_address_dly <= S_tx_write_address;

    end



    always @(posedge I_sys_clk1 or negedge I_reset_n) begin

        if(~I_reset_n)

            S_tx_write_data <= 32'b0;

        else if(I_trig_restart)

            S_tx_write_data  <= 32'b0;

        else if(I_rxdata2txbuff_en[0])

            if(I_adc_data_en & ~I_rxdata2txbuff_en[1])

                S_tx_write_data <= {I_adc_data_q,I_adc_data_i};

            else if(I_data_out_en & I_rxdata2txbuff_en[1])

                S_tx_write_data <= {I_data_out_q,I_data_out_i};

            else

                S_tx_write_data <= S_tx_write_data;

        else

            S_tx_write_data <= S_tx_write_data;

    end



    always @(posedge I_sys_clk1 or negedge I_reset_n) begin

        if(~I_reset_n)

            S_tx_write_en <= 1'b0;

        else if(I_trig_restart)

            S_tx_write_en <= 1'b0;

        else if(I_rxdata2txbuff_en[0])

            if(I_adc_data_en & ~I_rxdata2txbuff_en[1] | I_data_out_en & I_rxdata2txbuff_en[1])

                S_tx_write_en <= 1'b1;

            else

                S_tx_write_en <= 1'b0;

        else

            S_tx_write_en <= 1'b0;

    end



    always @(posedge I_sys_clk1 or negedge I_reset_n) begin

        if(~I_reset_n)

            S_tx_write_finish <= 1'h0;

        else if(I_trig_restart)

            S_tx_write_finish <= 1'h1;

        else if(S_tx_write_en & (S_tx_write_address == 19'd393215))

            S_tx_write_finish <= 1'h0;

        else

            S_tx_write_finish <= S_tx_write_finish;

    end





    // TX_BRAM TX_BRAM_U (

    //             .clka                    (I_sys_clk1             ),

    //             .wea                     (S_tx_write_en & ~S_tx_write_address[18] & S_tx_write_finish),

    //             .addra                   (S_tx_write_address[17:0]),

    //             .dina                    (S_tx_write_data        ),

    //             .douta                   (S_tx_data_out_1        ),

    //             .clkb                    (I_sys_clk              ),

    //             .web                     (I_MM_wr_pulse &  S_address_select2 & ~I_MM_address[20]),

    //             .addrb                   (I_MM_address[19:2]     ),

    //             .dinb                    (I_MM_write_data        ),

    //             .doutb                   (S_MM_read_data2_1      )

    //         );


//    TX_ERAM TX_ERAM_U
//            (
//                .doa                (S_tx_data_out_1),
//                .dia                (S_tx_write_data),
//                .addra              (S_tx_write_address[17:0]),
//                .wea                (S_tx_write_en & ~S_tx_write_address[18] & S_tx_write_finish),
//                .clka               (I_sys_clk1),
//                .dob                (S_MM_read_data2_1),
//                .addrb              (I_MM_address[19:2] ),
//                .clkb               (I_sys_clk),
//                .dib                (I_MM_write_data),
//                .web                (I_MM_wr_pulse &  S_address_select2 & ~I_MM_address[20])
//            );

    // TX_BRAM1 TX_BRAM_U1 (

    //              .clka                    (I_sys_clk1             ),

    //              .wea                     (S_tx_write_en & S_tx_write_address[18] & S_tx_write_finish),

    //              .addra                   (S_tx_write_address[16:0]),

    //              .dina                    (S_tx_write_data        ),

    //              .douta                   (S_tx_data_out_2        ),

    //              .clkb                    (I_sys_clk              ),

    //              .web                     (I_MM_wr_pulse &  S_address_select2 & I_MM_address[20]),

    //              .addrb                   (I_MM_address[18:2]     ),

    //              .dinb                    (I_MM_write_data        ),

    //              .doutb                   (S_MM_read_data2_2      )

    //          );

//TX_ERAM1 TX_ERAM1_U
//(
//                .doa                    (S_tx_data_out_2        ),
//                .dia                    (S_tx_write_data        ),
//                .addra                  (S_tx_write_address[16:0]),
//                .wea                    (S_tx_write_en & S_tx_write_address[18] & S_tx_write_finish),
//                .clka                   (I_sys_clk1),
//                .dob                    (S_MM_read_data2_2        ),
//                .addrb                  (I_MM_address[18:2]     ),
//                .clkb                   (I_sys_clk),
//                .dib                    (I_MM_write_data        ),
//                .web                    (I_MM_wr_pulse &  S_address_select2 & I_MM_address[20])
//);

    assign  O_MM_read_data2 = I_MM_address[20]           ? S_MM_read_data2_2 : S_MM_read_data2_1;

    assign  S_tx_data_out   = S_tx_write_address_dly[18] ? S_tx_data_out_2   : S_tx_data_out_1;



    always @(posedge I_sys_clk1 or negedge I_reset_n) begin

        if(~I_reset_n)

            O_dac_data_en <= 1'b0;

        else if(I_dac_ready)

            O_dac_data_en <= 1'b1;

        else

            O_dac_data_en <= 1'b0;

    end



assign  O_dac_data_i = S_tx_data_out[15:
                                         0];

assign  O_dac_data_q = S_tx_data_out[31:
                                         16];

    //================================DAC BRAM CONTROL==================================================

    //================================DAC BRAM CONTROL==================================================

    //================================DAC BRAM CONTROL==================================================





endmodule
