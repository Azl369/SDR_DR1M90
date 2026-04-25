`timescale 1ns / 1ps

module FPGA_Z7020_TOP_PIN(
        input                   DATA_CLK_P           ,       //AE13
        //input                   DATA_CLK_N           ,       //AF13
        input                   RX_FRAME_P           ,       //AF15
        //input                   RX_FRAME_N           ,       //AG15

        // input           [11:0]  S_RX_PDATA12        ,
        inout                   RX_D0_P              ,       //AE12
        // inout                   RX_D0_N              ,       //AF12
        inout                   RX_D1_P              ,       //AG12
        // inout                   RX_D1_N              ,       //AH12
        inout                   RX_D2_P              ,       //AJ15
        // inout                   RX_D2_N              ,       //AK15
        inout                   RX_D3_P              ,       //AE16
        // inout                   RX_D3_N              ,       //AE15
        inout                   RX_D4_P              ,       //AB12
        // inout                   RX_D4_N              ,       //AC12
        inout                   RX_D5_P              ,       //AA15
        // inout                   RX_D5_N              ,       //AA14

        output                  S_FB_CLK,
        // output                  FB_CLK_P             ,       //AD14
        // output                  FB_CLK_N             ,       //AD13


        output                  S_TX_PFRAME,
        // output                  TX_FRAME_P           ,       //AH14
        // output                  TX_FRAME_N           ,       //AH13

        // output              [11:0]  S_TX_PDATA12,
        inout                   TX_D0_P              ,       //AJ16
        // inout                   TX_D0_N              ,       //AK16
        inout                   TX_D1_P              ,       //AD16
        // inout                   TX_D1_N              ,       //AD15
        inout                   TX_D2_P              ,       //AH17
        // inout                   TX_D2_N              ,       //AH16
        inout                   TX_D3_P              ,       //AC14
        // inout                   TX_D3_N              ,       //AC13
        inout                   TX_D4_P              ,       //AF18
        // inout                   TX_D4_N              ,       //AF17
        inout                   TX_D5_P              ,       //AB15
        // inout                   TX_D5_N              ,       //AB14
        input                   CTRL_OUT0            ,       //AG26
        input                   CTRL_OUT1            ,       //AG27
        input                   CTRL_OUT2            ,       //AH28
        input                   CTRL_OUT3            ,       //AH29
        input                   CTRL_OUT4            ,       //AK27
        input                   CTRL_OUT5            ,       //AK28
        input                   CTRL_OUT6            ,       //AJ26
        input                   CTRL_OUT7            ,       //AK26
        output                  CTRL_IN0             ,       //AF30
        output                  CTRL_IN1             ,       //AG30
        output                  CTRL_IN2             ,       //AF29
        output                  CTRL_IN3             ,       //AG29
        output                  ENABLE               ,       //AE18
        output                  TXNRX                ,       //AE17
        output                  EN_AGC               ,       //AH26
        output                  SYNC_IN              ,       //AH27
        output  reg                RESETB               ,      //AD25
        //input                   CLK_OUT            ,       //AG17
        output                  CLK_OUT              ,       //AG17

        inout  SPI0_spi0_sclk_io,
        inout  SPI0_spi0_miso_io,
        inout  SPI0_spi0_mosi_io,
        inout  SPI0_spi0_ss_0_io,

                output                  SPI_DI               ,         //AJ28
                input                   SPI_DO               ,         //AJ29
                output                  SPI_ENB              ,         //AJ30
                output                  SPI_CLK              ,         //AK30

        //input                 BOARD_CLK            ,       //Y9
        input                   SYSCLK                      //H9   //50M


        // inout    [14:0]         DDR_addr             ,
        // inout    [2:0]          DDR_ba               ,
        // inout                   DDR_cas_n            ,
        // inout                   DDR_ck_n             ,
        // inout                   DDR_ck_p             ,
        // inout                   DDR_cke              ,
        // inout                   DDR_cs_n             ,
        // inout    [3:0]          DDR_dm               ,
        // inout    [31:0]         DDR_dq               ,
        // inout    [3:0]          DDR_dqs_n            ,
        // inout    [3:0]          DDR_dqs_p            ,
        // inout                   DDR_odt              ,
        // inout                   DDR_ras_n            ,
        // inout                   DDR_reset_n          ,
        // inout                   DDR_we_n             ,

        // inout                   FIXED_IO_ddr_vrn     ,
        // inout                   FIXED_IO_ddr_vrp     ,
        // inout    [53:0]         FIXED_IO_mio         ,
        // inout                   FIXED_IO_ps_clk      ,
        // inout                   FIXED_IO_ps_porb     ,
        // inout                   FIXED_IO_ps_srstb
    );

//    wire                 SPI_DI               ;         //AJ28
//    wire                 SPI_DO               ;         //AJ29
//    wire                 SPI_ENB              ;         //AJ30
//    wire                 SPI_CLK              ;         //AK30


    wire     [31:0]    M_AVALON_address           ;
    wire     [3:0]     M_AVALON_byteenable        ;
    wire               M_AVALON_read              ;
    wire     [31:0]    M_AVALON_readdata          ;
    wire               M_AVALON_readdatavalid     ;
    wire     [1:0]     M_AVALON_response          ;
    wire               M_AVALON_waitrequest       ;
    wire               M_AVALON_write             ;
    wire     [31:0]    M_AVALON_writedata         ;
    wire               M_AVALON_writeresponsevalid;
    wire     [31:0]    S_S00_AXI_araddr           ;
    wire     [1:0]     S_S00_AXI_arburst          ;
    wire     [3:0]     S_S00_AXI_arcache          ;
    wire     [5:0]     S_S00_AXI_arid             ;
    wire     [3:0]     S_S00_AXI_arlen            ;
    wire     [1:0]     S_S00_AXI_arlock           ;
    wire     [2:0]     S_S00_AXI_arprot           ;
    wire     [3:0]     S_S00_AXI_arqos            ;
    wire               S_S00_AXI_arready          ;
    wire     [3:0]     S_S00_AXI_arregion         ;
    wire     [2:0]     S_S00_AXI_arsize           ;
    wire     [0:0]     S_S00_AXI_aruser           ;
    wire               S_S00_AXI_arvalid          ;
    wire     [31:0]    S_S00_AXI_awaddr           ;
    wire     [1:0]     S_S00_AXI_awburst          ;
    wire     [3:0]     S_S00_AXI_awcache          ;
    wire     [5:0]     S_S00_AXI_awid             ;
    wire     [3:0]     S_S00_AXI_awlen            ;
    wire     [1:0]     S_S00_AXI_awlock           ;
    wire     [2:0]     S_S00_AXI_awprot           ;
    wire     [3:0]     S_S00_AXI_awqos            ;
    wire               S_S00_AXI_awready          ;
    wire     [3:0]     S_S00_AXI_awregion         ;
    wire     [2:0]     S_S00_AXI_awsize           ;
    wire     [0:0]     S_S00_AXI_awuser           ;
    wire               S_S00_AXI_awvalid          ;
    wire     [5:0]     S_S00_AXI_bid              ;
    wire               S_S00_AXI_bready           ;
    wire     [1:0]     S_S00_AXI_bresp            ;
    wire               S_S00_AXI_bvalid           ;
    wire     [63:0]    S_S00_AXI_rdata            ;
    wire     [5:0]     S_S00_AXI_rid              ;
    wire               S_S00_AXI_rlast            ;
    wire               S_S00_AXI_rready           ;
    wire     [1:0]     S_S00_AXI_rresp            ;
    wire     [0:0]     S_S00_AXI_ruser            ;
    wire               S_S00_AXI_rvalid           ;
    wire     [63:0]    S_S00_AXI_wdata            ;
    wire     [5:0]     S_S00_AXI_wid              ;
    wire               S_S00_AXI_wlast            ;
    wire               S_S00_AXI_wready           ;
    wire     [7:0]     S_S00_AXI_wstrb            ;
    wire     [0:0]     S_S00_AXI_wuser            ;
    wire               S_S00_AXI_wvalid           ;


    wire               SPI_0_io0_i                ;
    wire               SPI_0_io0_o                ;
    wire               SPI_0_io0_t                ;
    wire               SPI_0_io1_i                ;
    wire               SPI_0_io1_o                ;
    wire               SPI_0_io1_t                ;
    wire               SPI_0_sck_i                ;
    wire               SPI_0_sck_o                ;
    wire               SPI_0_sck_t                ;
    wire               SPI_0_ss1_o                ;
    wire               SPI_0_ss2_o                ;
    wire               SPI_0_ss_i                 ;
    wire               SPI_0_ss_o                 ;
    wire               SPI_0_ss_t                 ;

    wire               F_RESETB                   ;
    wire               FCLK_CLK0                  ;
    wire               FCLK_CLK1                  ;
    wire               FCLK_CLK2                  ;
    wire               FCLK_CLK3                  ;

    wire               S_SYS_CLK                  ;
    wire               BOARD_CLK                  ;


    wire SPI0_spi0_sclk_out ;
    wire SPI0_spi0_sclk_oe  ;
    wire SPI0_spi0_mosi_out ;
    wire SPI0_spi0_mosi_oe  ;
    wire SPI0_spi0_miso_out ;
    wire SPI0_spi0_miso_oe  ;
    wire SPI0_spi0_ss_0_out ;
    wire SPI0_spi0_ss_0_oe  ;
    wire SPI0_spi0_ss_1_out ;
    wire SPI0_spi0_ss_2_out ;
    wire SPI0_spi0_sclk_in  ;
    wire SPI0_spi0_mosi_in  ;
    wire SPI0_spi0_miso_in  ;
    wire SPI0_spi0_ss_0_in  ;

    localparam integer RESET_DELAY = 500_000;

    reg [18:0] cnt = 19'b0;        // 2^19 = 524288 > 500000

    always @(posedge SYSCLK) begin
        if (cnt < RESET_DELAY) begin
            cnt    <= cnt + 1'b1;
            RESETB <= 1'b0;    // ????????????
        end
        else begin
            RESETB <= 1'b1;    // ???????????
        end
    end


    design_0_wrapper CPU_ARM (
                         //    .DDR_addr                        (DDR_addr                              ),
                         //    .DDR_ba                          (DDR_ba                                ),
                         //    .DDR_cas_n                       (DDR_cas_n                             ),
                         //    .DDR_ck_n                        (DDR_ck_n                              ),
                         //    .DDR_ck_p                        (DDR_ck_p                              ),
                         //    .DDR_cke                         (DDR_cke                               ),
                         //    .DDR_cs_n                        (DDR_cs_n                              ),
                         //    .DDR_dm                          (DDR_dm                                ),
                         //    .DDR_dq                          (DDR_dq                                ),
                         //    .DDR_dqs_n                       (DDR_dqs_n                             ),
                         //    .DDR_dqs_p                       (DDR_dqs_p                             ),
                         //    .DDR_odt                         (DDR_odt                               ),
                         //    .DDR_ras_n                       (DDR_ras_n                             ),
                         //    .DDR_reset_n                     (DDR_reset_n                           ),
                         //    .DDR_we_n                        (DDR_we_n                              ),
                         .p2f_clk0                       (FCLK_CLK0                             ),//50M  CLK
                         .p2f_clk1                       (FCLK_CLK1                             ),//125M CLK
                         .p2f_clk2                       (FCLK_CLK2                             ),//20M  CLK
                         .p2f_clk3                       (FCLK_CLK3                             ),//40M  CLK
                         //    .FIXED_IO_ddr_vrn                (FIXED_IO_ddr_vrn                      ),
                         //    .FIXED_IO_ddr_vrp                (FIXED_IO_ddr_vrp                      ),
                         //    .FIXED_IO_mio                    (FIXED_IO_mio                          ),
                         //    .FIXED_IO_ps_clk                 (FIXED_IO_ps_clk                       ),
                         //    .FIXED_IO_ps_porb                (FIXED_IO_ps_porb                      ),
                         //    .FIXED_IO_ps_srstb               (FIXED_IO_ps_srstb                     ),

                         //    .M_AVALON_address                (M_AVALON_address                      ),
                         //    .M_AVALON_byteenable             (M_AVALON_byteenable                   ),
                         //    .M_AVALON_read                   (M_AVALON_read                         ),
                         //    .M_AVALON_readdata               (M_AVALON_readdata                     ),
                         //    .M_AVALON_readdatavalid          (M_AVALON_readdatavalid                ),
                         //    .M_AVALON_response               (M_AVALON_response                     ),
                         //    .M_AVALON_waitrequest            (M_AVALON_waitrequest                  ),
                         //    .M_AVALON_write                  (M_AVALON_write                        ),
                         //    .M_AVALON_writedata              (M_AVALON_writedata                    ),
                         //    .M_AVALON_writeresponsevalid     (M_AVALON_writeresponsevalid           ),

                         .avm_address                        (M_AVALON_address),
                         .avm_byteenable                     (M_AVALON_byteenable),
                         .avm_read                           (M_AVALON_read),
                         .avm_readdata                       (M_AVALON_readdata),
                         .avm_readdatavalid                  (M_AVALON_readdatavalid),
                         .avm_resp                           (M_AVALON_response                     ),
                         .avm_waitrequest                    (M_AVALON_waitrequest                  ),
                         .avm_write                          (M_AVALON_write                        ),
                         .avm_writedata                      (M_AVALON_writedata                    ),
                         .avm_writeresponsevalid             (M_AVALON_writeresponsevalid           ),




                         .peripheral_aresetn                         (F_RESETB                              ),
                         .refclk                          (S_SYS_CLK                             ),
                         .sys_clk_in                        (S_SYS_CLK),

                         .S_AXI_HP0_slave_hp0_axi_araddr                  (S_S00_AXI_araddr                      ),
                         .S_AXI_HP0_slave_hp0_axi_arburst                 (S_S00_AXI_arburst                     ),
                         .S_AXI_HP0_slave_hp0_axi_arcache                 (S_S00_AXI_arcache                     ),
                         .S_AXI_HP0_slave_hp0_axi_arid                    (S_S00_AXI_arid                        ),
                         .S_AXI_HP0_slave_hp0_axi_arlen                   (S_S00_AXI_arlen                       ),
                         .S_AXI_HP0_slave_hp0_axi_arlock                  (S_S00_AXI_arlock                      ),
                         .S_AXI_HP0_slave_hp0_axi_arprot                  (S_S00_AXI_arprot                      ),
                         .S_AXI_HP0_slave_hp0_axi_arqos                   (S_S00_AXI_arqos                       ),
                         .S_AXI_HP0_slave_hp0_axi_arready                 (S_S00_AXI_arready                     ),
                         //.S_AXI_HP0_slave_hp0_axi_arregion              (S_S00_AXI_arregio                     ),
                         .S_AXI_HP0_slave_hp0_axi_arsize                  (S_S00_AXI_arsize                      ),
                         //.S_AXI_HP0_slave_hp0_axi_aruser                (S_S00_AXI_aruser                      ),
                         .S_AXI_HP0_slave_hp0_axi_arvalid                 (S_S00_AXI_arvalid                     ),
                         .S_AXI_HP0_slave_hp0_axi_awaddr                  (S_S00_AXI_awaddr                      ),
                         .S_AXI_HP0_slave_hp0_axi_awburst                 (S_S00_AXI_awburst                     ),
                         .S_AXI_HP0_slave_hp0_axi_awcache                 (S_S00_AXI_awcache                     ),
                         .S_AXI_HP0_slave_hp0_axi_awid                    (S_S00_AXI_awid                        ),
                         .S_AXI_HP0_slave_hp0_axi_awlen                   (S_S00_AXI_awlen                       ),
                         .S_AXI_HP0_slave_hp0_axi_awlock                  (S_S00_AXI_awlock                      ),
                         .S_AXI_HP0_slave_hp0_axi_awprot                  (S_S00_AXI_awprot                      ),
                         .S_AXI_HP0_slave_hp0_axi_awqos                   (S_S00_AXI_awqos                       ),
                         .S_AXI_HP0_slave_hp0_axi_awready                 (S_S00_AXI_awready                     ),
                         //.S_AXI_HP0_slave_hp0_axi_awregion              (S_S00_AXI_awregio                     ),
                         .S_AXI_HP0_slave_hp0_axi_awsize                  (S_S00_AXI_awsize                      ),
                         //.S_AXI_HP0_slave_hp0_axi_awuser                (S_S00_AXI_awuser                      ),
                         .S_AXI_HP0_slave_hp0_axi_awvalid                 (S_S00_AXI_awvalid                     ),
                         .S_AXI_HP0_slave_hp0_axi_bid                     (S_S00_AXI_bid                         ),
                         .S_AXI_HP0_slave_hp0_axi_bready                  (S_S00_AXI_bready                      ),
                         .S_AXI_HP0_slave_hp0_axi_bresp                   (S_S00_AXI_bresp                       ),
                         .S_AXI_HP0_slave_hp0_axi_bvalid                  (S_S00_AXI_bvalid                      ),
                         .S_AXI_HP0_slave_hp0_axi_rdata                   (S_S00_AXI_rdata                       ),
                         .S_AXI_HP0_slave_hp0_axi_rid                     (S_S00_AXI_rid                         ),
                         .S_AXI_HP0_slave_hp0_axi_rlast                   (S_S00_AXI_rlast                       ),
                         .S_AXI_HP0_slave_hp0_axi_rready                  (S_S00_AXI_rready                      ),
                         .S_AXI_HP0_slave_hp0_axi_rresp                   (S_S00_AXI_rresp                       ),
                         //.S_AXI_HP0_slave_hp0_axi_ruser                 (S_S00_AXI_ruser                       ),
                         .S_AXI_HP0_slave_hp0_axi_rvalid                  (S_S00_AXI_rvalid                      ),
                         .S_AXI_HP0_slave_hp0_axi_wdata                   (S_S00_AXI_wdata                       ),
                         //.S_AXI_HP0_slave_hp0_axi_wid                     (S_S00_AXI_wid                         ),
                         .S_AXI_HP0_slave_hp0_axi_wlast                   (S_S00_AXI_wlast                       ),
                         .S_AXI_HP0_slave_hp0_axi_wready                  (S_S00_AXI_wready                      ),
                         .S_AXI_HP0_slave_hp0_axi_wstrb                   (S_S00_AXI_wstrb                       ),
                         //.S_AXI_HP0_slave_hp0_axi_wuser                 (S_S00_AXI_wuser                       ),
                         .S_AXI_HP0_slave_hp0_axi_wvalid                  (S_S00_AXI_wvalid                      ),

                         //    .SPI_0_io0_i                     (SPI_0_io0_i                           ),
                         //    .SPI_0_io0_o                     (SPI_0_io0_o                           ),
                         //    .SPI_0_io0_t                     (SPI_0_io0_t                           ),
                         //    .SPI_0_io1_i                     (SPI_0_io1_i                           ),
                         //    .SPI_0_io1_o                     (SPI_0_io1_o                           ),
                         //    .SPI_0_io1_t                     (SPI_0_io1_t                           ),
                         //    .SPI_0_sck_i                     (SPI_0_sck_i                           ),
                         //    .SPI_0_sck_o                     (SPI_0_sck_o                           ),
                         //    .SPI_0_sck_t                     (SPI_0_sck_t                           ),
                         //    .SPI_0_ss1_o                     (SPI_0_ss1_o                           ),
                         //    .SPI_0_ss2_o                     (SPI_0_ss2_o                           ),
                         //    .SPI_0_ss_i                      (SPI_0_ss_i                            ),
                         //    .SPI_0_ss_o                      (SPI_0_ss_o                            ),
                         //    .SPI_0_ss_t                      (SPI_0_ss_t                            )

                         //    .SPI0_spi0_sclk_io 									(SPI0_spi0_sclk_io),
                         //    .SPI0_spi0_miso_io 									(SPI0_spi0_miso_io),
                         //    .SPI0_spi0_mosi_io 									(SPI0_spi0_mosi_io),
                         //    .SPI0_spi0_ss_0_io 									(SPI0_spi0_ss_0_io),
                         // .SPI0_spi0_ss_1_out                                 (SPI0_spi0_ss_1_out),
                         // .SPI0_spi0_ss_2_out                                 (SPI0_spi0_ss_2_out)

                         .SPI0_spi0_sclk_io                            (SPI0_spi0_sclk_io),
                         .SPI0_spi0_miso_io                            (SPI0_spi0_miso_io),
                         .SPI0_spi0_mosi_io                            (SPI0_spi0_mosi_io),
                         .SPI0_spi0_ss_0_io                            (SPI0_spi0_ss_0_io),

                         //                         .SPI0_spi0_sclk_out                             (SPI0_spi0_sclk_out   ),
                         //                         .SPI0_spi0_sclk_oe                              (SPI0_spi0_sclk_oe    ),
                         //                         .SPI0_spi0_mosi_out                             (SPI0_spi0_mosi_out   ),
                         //                         .SPI0_spi0_mosi_oe                              (SPI0_spi0_mosi_oe    ),
                         //                         .SPI0_spi0_miso_out                             (SPI0_spi0_miso_out   ),
                         //                         .SPI0_spi0_miso_oe                              (SPI0_spi0_miso_oe    ),
                         //                         .SPI0_spi0_ss_0_out                             (SPI0_spi0_ss_0_out   ),
                         //                         .SPI0_spi0_ss_0_oe                              (SPI0_spi0_ss_0_oe    ),
                         .SPI0_spi0_ss_1_out                             (SPI0_spi0_ss_1_out   ),
                         .SPI0_spi0_ss_2_out                             (SPI0_spi0_ss_2_out   )
                         //                         .SPI0_spi0_sclk_in                              (SPI0_spi0_sclk_in    )
                         //                         .SPI0_spi0_mosi_in                              (SPI0_spi0_mosi_in    ),
                         //                         .SPI0_spi0_miso_in                              (SPI0_spi0_miso_in    ),
                         //                         .SPI0_spi0_ss_0_in                              (SPI0_spi0_ss_0_in    )

                     );



    // SCK from master to slave
    assign SPI_0_sck_o = SPI0_spi0_sclk_out;
    assign SPI_0_sck_t = SPI0_spi0_sclk_oe;  // ?????????

    // SCK from slave to master
    assign SPI0_spi0_sclk_in = SPI_0_sck_i;

    // MOSI from master to slave
    assign SPI_0_io0_o = SPI0_spi0_mosi_out;
    assign SPI_0_io0_t = SPI0_spi0_mosi_oe;  // ?????????

    // MOSI from slave to master
    assign SPI0_spi0_mosi_in = SPI_0_io0_i;

    // MISO from master to slave (driven by slave)
    assign SPI_0_io1_o = SPI0_spi0_miso_out;
    assign SPI_0_io1_t = SPI0_spi0_miso_oe;  // ?????????

    // MISO from slave to master
    assign SPI0_spi0_miso_in = SPI_0_io1_i;

    // SS0 from master to slave
    assign SPI_0_ss_o = SPI0_spi0_ss_0_out;
    assign SPI_0_ss_t = SPI0_spi0_ss_0_oe;  // ?????????

    // SS0 from slave to master
    assign SPI0_spi0_ss_0_in = SPI_0_ss_i;

    // SS1/SS2 from slave to master
    assign SPI_0_ss1_o = SPI_0_ss1_o;
    assign SPI_0_ss2_o = SPI_0_ss2_o;

    FPGA_TOP
        #
        (
            .BOARD_706_702               (0                                      )
        )
        FPGA_TOP_U(
            .I_reset_n                       (F_RESETB                               ),
            .I_BOARD_CLK                     (SYSCLK                              ),//50M
            .O_SYS_CLK                       (S_SYS_CLK                              ),//250M

            .I_DATA_CLK_P                    (DATA_CLK_P                             ),//AE13
            //.I_DATA_CLK_N                    (DATA_CLK_N                             ),//AF13
            .I_RX_FRAME_P                    (RX_FRAME_P                             ),//AF15
            //.I_RX_FRAME_N                    (RX_FRAME_N                             ),//AG15
            .I_RX_D0_P                       (RX_D0_P                                ),//AE12
            // .I_RX_D0_N                       (RX_D0_N                                ),//AF12
            .I_RX_D1_P                       (RX_D1_P                                ),//AG12
            // .I_RX_D1_N                       (RX_D1_N                                ),//AH12
            .I_RX_D2_P                       (RX_D2_P                                ),//AJ15
            // .I_RX_D2_N                       (RX_D2_N                                ),//AK15
            .I_RX_D3_P                       (RX_D3_P                                ),//AE16
            // .I_RX_D3_N                       (RX_D3_N                                ),//AE15
            .I_RX_D4_P                       (RX_D4_P                                ),//AB12
            // .I_RX_D4_N                       (RX_D4_N                                ),//AC12
            .I_RX_D5_P                       (RX_D5_P                                ),//AA15
            // .I_RX_D5_N                       (RX_D5_N                                ),//AA14
            // .S_RX_PDATA12                    (S_RX_PDATA12),
            // .S_TX_PDATA12                    (S_TX_PDATA12),

            .S_FB_CLK                         (S_FB_CLK),
            // .O_FB_CLK_P                      (FB_CLK_P                               ),//AD14
            // .O_FB_CLK_N                      (FB_CLK_N                               ),//AD13

            .S_TX_PFRAME                     (S_TX_PFRAME),
            // .O_TX_FRAME_P                    (TX_FRAME_P                             ),//AH14
            // .O_TX_FRAME_N                    (TX_FRAME_N                             ),//AH13
            .O_TX_D0_P                       (TX_D0_P                                ),//AJ16
            // .O_TX_D0_N                       (TX_D0_N                                ),//AK16
            .O_TX_D1_P                       (TX_D1_P                                ),//AD16
            // .O_TX_D1_N                       (TX_D1_N                                ),//AD15
            .O_TX_D2_P                       (TX_D2_P                                ),//AH17
            // .O_TX_D2_N                       (TX_D2_N                                ),//AH16
            .O_TX_D3_P                       (TX_D3_P                                ),//AC14
            // .O_TX_D3_N                       (TX_D3_N                                ),//AC13
            .O_TX_D4_P                       (TX_D4_P                                ),//AF18
            // .O_TX_D4_N                       (TX_D4_N                                ),//AF17
            .O_TX_D5_P                       (TX_D5_P                                ),//AB15
            // .O_TX_D5_N                       (TX_D5_N                                ),//AB14

            .I_CTRL_OUT0                     (CTRL_OUT0                              ),//AG26
            .I_CTRL_OUT1                     (CTRL_OUT1                              ),//AG27
            .I_CTRL_OUT2                     (CTRL_OUT2                              ),//AH28
            .I_CTRL_OUT3                     (CTRL_OUT3                              ),//AH29
            .I_CTRL_OUT4                     (CTRL_OUT4                              ),//AK27
            .I_CTRL_OUT5                     (CTRL_OUT5                              ),//AK28
            .I_CTRL_OUT6                     (CTRL_OUT6                              ),//AJ26
            .I_CTRL_OUT7                     (CTRL_OUT7                              ),//AK26
            .O_CTRL_IN0                      (CTRL_IN0                               ),//AF30
            .O_CTRL_IN1                      (CTRL_IN1                               ),//AG30
            .O_CTRL_IN2                      (CTRL_IN2                               ),//AF29
            .O_CTRL_IN3                      (CTRL_IN3                               ),//AG29
            .O_ENABLE                        (ENABLE                                 ),//AE18
            .O_TXNRX                         (TXNRX                                  ),//AE17
            .O_EN_AGC                        (EN_AGC                                 ),//AH26
            .O_SYNC_IN                       (SYNC_IN                                ),//AH27
            .O_RESETB                        (/*RESETB*/                                 ),//AD25
            //.I_CLK_OUT                     (CLK_OUT                                ),//AG17
            .O_CLK_OUT                       (CLK_OUT                                ),//AG17
            .O_SPI_DI                        (SPI_DI                                 ),//AJ28
            .I_SPI_DO                        (SPI_DO                                 ),//AJ29
            .O_SPI_ENB                       (SPI_ENB                                ),//AJ30
            .O_SPI_CLK                       (SPI_CLK                                ),//AK30

            .O_SPI_0_io0_i                   (SPI_0_io0_i                            ),
            .I_SPI_0_io0_o                   (SPI_0_io0_o                            ),
            .I_SPI_0_io0_t                   (SPI_0_io0_t                            ),
            .O_SPI_0_io1_i                   (SPI_0_io1_i                            ),
            .I_SPI_0_io1_o                   (SPI_0_io1_o                            ),
            .I_SPI_0_io1_t                   (SPI_0_io1_t                            ),
            .O_SPI_0_sck_i                   (SPI_0_sck_i                            ),
            .I_SPI_0_sck_o                   (SPI_0_sck_o                            ),
            .I_SPI_0_sck_t                   (SPI_0_sck_t                            ),
            .I_SPI_0_ss1_o                   (SPI_0_ss1_o                            ),
            .I_SPI_0_ss2_o                   (SPI_0_ss2_o                            ),
            .O_SPI_0_ss_i                    (SPI_0_ss_i                             ),
            .I_SPI_0_ss_o                    (SPI_0_ss_o                             ),
            .I_SPI_0_ss_t                    (SPI_0_ss_t                             ),

            .I_M_AVALON_address              (M_AVALON_address                       ),
            .I_M_AVALON_byteenable           (M_AVALON_byteenable                    ),
            .I_M_AVALON_read                 (M_AVALON_read                          ),
            .O_M_AVALON_readdata             (M_AVALON_readdata                      ),
            .O_M_AVALON_readdatavalid        (M_AVALON_readdatavalid                 ),
            .O_M_AVALON_response             (M_AVALON_response                      ),
            .O_M_AVALON_waitrequest          (M_AVALON_waitrequest                   ),
            .I_M_AVALON_write                (M_AVALON_write                         ),
            .I_M_AVALON_writedata            (M_AVALON_writedata                     ),
            .O_M_AVALON_writeresponsevalid   (M_AVALON_writeresponsevalid            ),

            .O_S00_AXI_araddr                (S_S00_AXI_araddr                       ),
            .O_S00_AXI_arburst               (S_S00_AXI_arburst                      ),
            .O_S00_AXI_arcache               (S_S00_AXI_arcache                      ),
            .O_S00_AXI_arid                  (S_S00_AXI_arid                         ),
            .O_S00_AXI_arlen                 (S_S00_AXI_arlen                        ),
            .O_S00_AXI_arlock                (S_S00_AXI_arlock                       ),
            .O_S00_AXI_arprot                (S_S00_AXI_arprot                       ),
            .O_S00_AXI_arqos                 (S_S00_AXI_arqos                        ),
            .I_S00_AXI_arready               (S_S00_AXI_arready                      ),
            .O_S00_AXI_arregion              (S_S00_AXI_arregio                      ),
            .O_S00_AXI_arsize                (S_S00_AXI_arsize                       ),
            .O_S00_AXI_aruser                (S_S00_AXI_aruser                       ),
            .O_S00_AXI_arvalid               (S_S00_AXI_arvalid                      ),
            .O_S00_AXI_awaddr                (S_S00_AXI_awaddr                       ),
            .O_S00_AXI_awburst               (S_S00_AXI_awburst                      ),
            .O_S00_AXI_awcache               (S_S00_AXI_awcache                      ),
            .O_S00_AXI_awid                  (S_S00_AXI_awid                         ),
            .O_S00_AXI_awlen                 (S_S00_AXI_awlen                        ),
            .O_S00_AXI_awlock                (S_S00_AXI_awlock                       ),
            .O_S00_AXI_awprot                (S_S00_AXI_awprot                       ),
            .O_S00_AXI_awqos                 (S_S00_AXI_awqos                        ),
            .I_S00_AXI_awready               (S_S00_AXI_awready                      ),
            .O_S00_AXI_awregion              (S_S00_AXI_awregio                      ),
            .O_S00_AXI_awsize                (S_S00_AXI_awsize                       ),
            .O_S00_AXI_awuser                (S_S00_AXI_awuser                       ),
            .O_S00_AXI_awvalid               (S_S00_AXI_awvalid                      ),
            .I_S00_AXI_bid                   (S_S00_AXI_bid                          ),
            .O_S00_AXI_bready                (S_S00_AXI_bready                       ),
            .I_S00_AXI_bresp                 (S_S00_AXI_bresp                        ),
            .I_S00_AXI_bvalid                (S_S00_AXI_bvalid                       ),
            .I_S00_AXI_rdata                 (S_S00_AXI_rdata                        ),
            .I_S00_AXI_rid                   (S_S00_AXI_rid                          ),
            .I_S00_AXI_rlast                 (S_S00_AXI_rlast                        ),
            .O_S00_AXI_rready                (S_S00_AXI_rready                       ),
            .I_S00_AXI_rresp                 (S_S00_AXI_rresp                        ),
            .I_S00_AXI_ruser                 (S_S00_AXI_ruser                        ),
            .I_S00_AXI_rvalid                (S_S00_AXI_rvalid                       ),
            .O_S00_AXI_wdata                 (S_S00_AXI_wdata                        ),
            .O_S00_AXI_wid                   (S_S00_AXI_wid                          ),
            .O_S00_AXI_wlast                 (S_S00_AXI_wlast                        ),
            .I_S00_AXI_wready                (S_S00_AXI_wready                       ),
            .O_S00_AXI_wstrb                 (S_S00_AXI_wstrb                        ),
            .O_S00_AXI_wuser                 (S_S00_AXI_wuser                        ),
            .O_S00_AXI_wvalid                (S_S00_AXI_wvalid                       )
        );















endmodule

