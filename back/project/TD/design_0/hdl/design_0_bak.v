module design_0 (
    // inout     wire              SPI0_spi0_sclk_io ,
    // inout     wire              SPI0_spi0_miso_io ,
    // inout     wire              SPI0_spi0_mosi_io ,
    // inout     wire              SPI0_spi0_ss_0_io ,

    output SPI0_spi0_sclk_out,
    input  SPI0_spi0_sclk_in,
    output SPI0_spi0_sclk_oe,

    output SPI0_spi0_mosi_out,
    input  SPI0_spi0_mosi_in,
    output SPI0_spi0_mosi_oe,

    output SPI0_spi0_miso_out,
    input  SPI0_spi0_miso_in,
    output SPI0_spi0_miso_oe,

    output SPI0_spi0_ss_0_out,
    input  SPI0_spi0_ss_0_in,
    output SPI0_spi0_ss_0_oe,

    input     wire              refclk ,
    input     wire       [32:0] S_AXI_HP0_slave_hp0_axi_araddr ,
    input     wire        [1:0] S_AXI_HP0_slave_hp0_axi_arburst ,
    input     wire        [3:0] S_AXI_HP0_slave_hp0_axi_arcache ,
    input     wire        [5:0] S_AXI_HP0_slave_hp0_axi_arid ,
    input     wire        [3:0] S_AXI_HP0_slave_hp0_axi_arlen ,
    input     wire              S_AXI_HP0_slave_hp0_axi_arlock ,
    input     wire        [2:0] S_AXI_HP0_slave_hp0_axi_arprot ,
    input     wire        [3:0] S_AXI_HP0_slave_hp0_axi_arqos ,
    input     wire        [1:0] S_AXI_HP0_slave_hp0_axi_arsize ,
    input     wire              S_AXI_HP0_slave_hp0_axi_arvalid ,
    input     wire       [32:0] S_AXI_HP0_slave_hp0_axi_awaddr ,
    input     wire        [1:0] S_AXI_HP0_slave_hp0_axi_awburst ,
    input     wire        [3:0] S_AXI_HP0_slave_hp0_axi_awcache ,
    input     wire        [5:0] S_AXI_HP0_slave_hp0_axi_awid ,
    input     wire        [3:0] S_AXI_HP0_slave_hp0_axi_awlen ,
    input     wire              S_AXI_HP0_slave_hp0_axi_awlock ,
    input     wire        [2:0] S_AXI_HP0_slave_hp0_axi_awprot ,
    input     wire        [3:0] S_AXI_HP0_slave_hp0_axi_awqos ,
    input     wire        [1:0] S_AXI_HP0_slave_hp0_axi_awsize ,
    input     wire              S_AXI_HP0_slave_hp0_axi_awvalid ,
    input     wire              S_AXI_HP0_slave_hp0_axi_bready ,
    input     wire              S_AXI_HP0_slave_hp0_axi_rready ,
    input     wire       [63:0] S_AXI_HP0_slave_hp0_axi_wdata ,
    input     wire              S_AXI_HP0_slave_hp0_axi_wlast ,
    input     wire        [7:0] S_AXI_HP0_slave_hp0_axi_wstrb ,
    input     wire              S_AXI_HP0_slave_hp0_axi_wvalid ,
    output    wire              SPI0_spi0_ss_1_out ,
    output    wire              SPI0_spi0_ss_2_out ,
    output    wire              peripheral_aresetn ,
    output    wire              p2f_clk0 ,
    output    wire              p2f_clk1 ,
    output    wire              p2f_clk2 ,
    output    wire              p2f_clk3 ,
    output    wire              S_AXI_HP0_slave_hp0_axi_arready ,
    output    wire              S_AXI_HP0_slave_hp0_axi_awready ,
    output    wire        [5:0] S_AXI_HP0_slave_hp0_axi_bid ,
    output    wire        [1:0] S_AXI_HP0_slave_hp0_axi_bresp ,
    output    wire              S_AXI_HP0_slave_hp0_axi_bvalid ,
    output    wire       [63:0] S_AXI_HP0_slave_hp0_axi_rdata ,
    output    wire        [5:0] S_AXI_HP0_slave_hp0_axi_rid ,
    output    wire              S_AXI_HP0_slave_hp0_axi_rlast ,
    output    wire        [1:0] S_AXI_HP0_slave_hp0_axi_rresp ,
    output    wire              S_AXI_HP0_slave_hp0_axi_rvalid ,
    output    wire              S_AXI_HP0_slave_hp0_axi_wready
); 
    wire              w_port__ARM_Processor_System_0__p2f_rst0_n ;
    wire              w_port__Processor_System_Reset_0__external_reset ;
    wire              w_net__ARM_Processor_System_0__p2f_rst0_n ; 

    wire              w_port__ARM_Processor_System_0__spi0_miso_oe ;
    wire              w_net__ARM_Processor_System_0__spi0_miso_oe ; 

    wire              w_port__ARM_Processor_System_0__spi0_miso_out ;
    wire              w_net__ARM_Processor_System_0__spi0_miso_out ; 

    wire              w_port__ARM_Processor_System_0__spi0_mosi_oe ;
    wire              w_net__ARM_Processor_System_0__spi0_mosi_oe ; 

    wire              w_port__ARM_Processor_System_0__spi0_mosi_out ;
    wire              w_net__ARM_Processor_System_0__spi0_mosi_out ; 

    wire              w_port__ARM_Processor_System_0__spi0_sclk_oe ;
    wire              w_net__ARM_Processor_System_0__spi0_sclk_oe ; 

    wire              w_port__ARM_Processor_System_0__spi0_sclk_out ;
    wire              w_net__ARM_Processor_System_0__spi0_sclk_out ; 

    wire              w_port__ARM_Processor_System_0__spi0_ss_0_oe ;
    wire              w_net__ARM_Processor_System_0__spi0_ss_0_oe ; 

    wire              w_port__ARM_Processor_System_0__spi0_ss_0_out ;
    wire              w_net__ARM_Processor_System_0__spi0_ss_0_out ; 

    wire              w_port__ARM_Processor_System_0__spi0_ss_1_out ;
    wire              w_net__ARM_Processor_System_0__spi0_ss_1_out ; 

    wire              w_port__ARM_Processor_System_0__spi0_ss_2_out ;
    wire              w_net__ARM_Processor_System_0__spi0_ss_2_out ; 

    wire              w_port__PLL_0__clk0_out ;
    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_aclk ;
    wire              w_port__ARM_Processor_System_0__master_gp0_axi_aclk ;
    wire              w_port__Processor_System_Reset_0__clk ;
    wire              w_net__PLL_0__clk0_out ; 

    wire              w_port__PLL_0__lock ;
    wire              w_port__Processor_System_Reset_0__pll_locked ;
    wire              w_net__PLL_0__lock ; 

    wire [0:0]        w_port__Processor_System_Reset_0__peripheral_aresetn ;
    wire [0:0]        w_net__Processor_System_Reset_0__peripheral_aresetn ; 

    wire              w_port__ARM_Processor_System_0__spi0_miso_in ;
    wire              w_net__SPI0_spi0_miso_in ; 

    wire              w_port__ARM_Processor_System_0__spi0_mosi_in ;
    wire              w_net__SPI0_spi0_mosi_in ; 

    wire              w_port__ARM_Processor_System_0__spi0_sclk_in ;
    wire              w_net__SPI0_spi0_sclk_in ; 

    wire              w_port__ARM_Processor_System_0__spi0_ss_0_in ;
    wire              w_net__SPI0_spi0_ss_0_in ; 

    wire              w_port__PLL_0__refclk ;
    wire              w_net__refclk ; 


    wire              w_port__ARM_Processor_System_0__p2f_clk0 ;
    wire              w_net__ARM_Processor_System_0__p2f_clk0 ; 

    wire              w_port__ARM_Processor_System_0__p2f_clk1 ;
    wire              w_net__ARM_Processor_System_0__p2f_clk1 ; 

    wire              w_port__ARM_Processor_System_0__p2f_clk2 ;
    wire              w_net__ARM_Processor_System_0__p2f_clk2 ; 

    wire              w_port__ARM_Processor_System_0__p2f_clk3 ;
    wire              w_net__ARM_Processor_System_0__p2f_clk3 ; 


    wire [32:0]       w_port__ARM_Processor_System_0__slave_hp0_axi_araddr ;
    wire [32:0]       w_net__S_AXI_HP0_slave_hp0_axi_araddr ; 

    wire [1:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_arburst ;
    wire [1:0]        w_net__S_AXI_HP0_slave_hp0_axi_arburst ; 

    wire [3:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_arcache ;
    wire [3:0]        w_net__S_AXI_HP0_slave_hp0_axi_arcache ; 

    wire [5:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_arid ;
    wire [5:0]        w_net__S_AXI_HP0_slave_hp0_axi_arid ; 

    wire [3:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_arlen ;
    wire [3:0]        w_net__S_AXI_HP0_slave_hp0_axi_arlen ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_arlock ;
    wire              w_net__S_AXI_HP0_slave_hp0_axi_arlock ; 

    wire [2:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_arprot ;
    wire [2:0]        w_net__S_AXI_HP0_slave_hp0_axi_arprot ; 

    wire [3:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_arqos ;
    wire [3:0]        w_net__S_AXI_HP0_slave_hp0_axi_arqos ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_arready ;
    wire              w_net__ARM_Processor_System_0__slave_hp0_axi_arready ; 

    wire [1:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_arsize ;
    wire [1:0]        w_net__S_AXI_HP0_slave_hp0_axi_arsize ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_arvalid ;
    wire              w_net__S_AXI_HP0_slave_hp0_axi_arvalid ; 

    wire [32:0]       w_port__ARM_Processor_System_0__slave_hp0_axi_awaddr ;
    wire [32:0]       w_net__S_AXI_HP0_slave_hp0_axi_awaddr ; 

    wire [1:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_awburst ;
    wire [1:0]        w_net__S_AXI_HP0_slave_hp0_axi_awburst ; 

    wire [3:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_awcache ;
    wire [3:0]        w_net__S_AXI_HP0_slave_hp0_axi_awcache ; 

    wire [5:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_awid ;
    wire [5:0]        w_net__S_AXI_HP0_slave_hp0_axi_awid ; 

    wire [3:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_awlen ;
    wire [3:0]        w_net__S_AXI_HP0_slave_hp0_axi_awlen ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_awlock ;
    wire              w_net__S_AXI_HP0_slave_hp0_axi_awlock ; 

    wire [2:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_awprot ;
    wire [2:0]        w_net__S_AXI_HP0_slave_hp0_axi_awprot ; 

    wire [3:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_awqos ;
    wire [3:0]        w_net__S_AXI_HP0_slave_hp0_axi_awqos ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_awready ;
    wire              w_net__ARM_Processor_System_0__slave_hp0_axi_awready ; 

    wire [1:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_awsize ;
    wire [1:0]        w_net__S_AXI_HP0_slave_hp0_axi_awsize ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_awvalid ;
    wire              w_net__S_AXI_HP0_slave_hp0_axi_awvalid ; 

    wire [5:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_bid ;
    wire [5:0]        w_net__ARM_Processor_System_0__slave_hp0_axi_bid ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_bready ;
    wire              w_net__S_AXI_HP0_slave_hp0_axi_bready ; 

    wire [1:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_bresp ;
    wire [1:0]        w_net__ARM_Processor_System_0__slave_hp0_axi_bresp ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_bvalid ;
    wire              w_net__ARM_Processor_System_0__slave_hp0_axi_bvalid ; 

    wire [63:0]       w_port__ARM_Processor_System_0__slave_hp0_axi_rdata ;
    wire [63:0]       w_net__ARM_Processor_System_0__slave_hp0_axi_rdata ; 

    wire [5:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_rid ;
    wire [5:0]        w_net__ARM_Processor_System_0__slave_hp0_axi_rid ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_rlast ;
    wire              w_net__ARM_Processor_System_0__slave_hp0_axi_rlast ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_rready ;
    wire              w_net__S_AXI_HP0_slave_hp0_axi_rready ; 

    wire [1:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_rresp ;
    wire [1:0]        w_net__ARM_Processor_System_0__slave_hp0_axi_rresp ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_rvalid ;
    wire              w_net__ARM_Processor_System_0__slave_hp0_axi_rvalid ; 

    wire [63:0]       w_port__ARM_Processor_System_0__slave_hp0_axi_wdata ;
    wire [63:0]       w_net__S_AXI_HP0_slave_hp0_axi_wdata ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_wlast ;
    wire              w_net__S_AXI_HP0_slave_hp0_axi_wlast ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_wready ;
    wire              w_net__ARM_Processor_System_0__slave_hp0_axi_wready ; 

    wire [7:0]        w_port__ARM_Processor_System_0__slave_hp0_axi_wstrb ;
    wire [7:0]        w_net__S_AXI_HP0_slave_hp0_axi_wstrb ; 

    wire              w_port__ARM_Processor_System_0__slave_hp0_axi_wvalid ;
    wire              w_net__S_AXI_HP0_slave_hp0_axi_wvalid ; 

    assign w_net__ARM_Processor_System_0__p2f_rst0_n = w_port__ARM_Processor_System_0__p2f_rst0_n ;
    assign w_port__Processor_System_Reset_0__external_reset = w_net__ARM_Processor_System_0__p2f_rst0_n ;

    assign w_net__ARM_Processor_System_0__spi0_ss_1_out = w_port__ARM_Processor_System_0__spi0_ss_1_out ;
    assign SPI0_spi0_ss_1_out = w_net__ARM_Processor_System_0__spi0_ss_1_out ;

    assign w_net__ARM_Processor_System_0__spi0_ss_2_out = w_port__ARM_Processor_System_0__spi0_ss_2_out ;
    assign SPI0_spi0_ss_2_out = w_net__ARM_Processor_System_0__spi0_ss_2_out ;

    assign w_net__PLL_0__clk0_out = w_port__PLL_0__clk0_out ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_aclk = w_net__PLL_0__clk0_out ;
    assign w_port__ARM_Processor_System_0__master_gp0_axi_aclk = w_net__PLL_0__clk0_out ;
    assign w_port__Processor_System_Reset_0__clk = w_net__PLL_0__clk0_out ;

    assign w_net__PLL_0__lock = w_port__PLL_0__lock ;
    assign w_port__Processor_System_Reset_0__pll_locked = w_net__PLL_0__lock ;

    assign w_net__Processor_System_Reset_0__peripheral_aresetn = w_port__Processor_System_Reset_0__peripheral_aresetn ;
    assign peripheral_aresetn = w_net__Processor_System_Reset_0__peripheral_aresetn ;

    assign w_net__refclk = refclk ;
    assign w_port__PLL_0__refclk = w_net__refclk ;


    assign w_net__ARM_Processor_System_0__p2f_clk0 = w_port__ARM_Processor_System_0__p2f_clk0 ;
    assign p2f_clk0 = w_net__ARM_Processor_System_0__p2f_clk0 ;

    assign w_net__ARM_Processor_System_0__p2f_clk1 = w_port__ARM_Processor_System_0__p2f_clk1 ;
    assign p2f_clk1 = w_net__ARM_Processor_System_0__p2f_clk1 ;

    assign w_net__ARM_Processor_System_0__p2f_clk2 = w_port__ARM_Processor_System_0__p2f_clk2 ;
    assign p2f_clk2 = w_net__ARM_Processor_System_0__p2f_clk2 ;

    assign w_net__ARM_Processor_System_0__p2f_clk3 = w_port__ARM_Processor_System_0__p2f_clk3 ;
    assign p2f_clk3 = w_net__ARM_Processor_System_0__p2f_clk3 ;


    assign w_net__S_AXI_HP0_slave_hp0_axi_araddr = S_AXI_HP0_slave_hp0_axi_araddr ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_araddr = w_net__S_AXI_HP0_slave_hp0_axi_araddr ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_arburst = S_AXI_HP0_slave_hp0_axi_arburst ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_arburst = w_net__S_AXI_HP0_slave_hp0_axi_arburst ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_arcache = S_AXI_HP0_slave_hp0_axi_arcache ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_arcache = w_net__S_AXI_HP0_slave_hp0_axi_arcache ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_arid = S_AXI_HP0_slave_hp0_axi_arid ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_arid = w_net__S_AXI_HP0_slave_hp0_axi_arid ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_arlen = S_AXI_HP0_slave_hp0_axi_arlen ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_arlen = w_net__S_AXI_HP0_slave_hp0_axi_arlen ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_arlock = S_AXI_HP0_slave_hp0_axi_arlock ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_arlock = w_net__S_AXI_HP0_slave_hp0_axi_arlock ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_arprot = S_AXI_HP0_slave_hp0_axi_arprot ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_arprot = w_net__S_AXI_HP0_slave_hp0_axi_arprot ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_arqos = S_AXI_HP0_slave_hp0_axi_arqos ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_arqos = w_net__S_AXI_HP0_slave_hp0_axi_arqos ;

    assign w_net__ARM_Processor_System_0__slave_hp0_axi_arready = w_port__ARM_Processor_System_0__slave_hp0_axi_arready ;
    assign S_AXI_HP0_slave_hp0_axi_arready = w_net__ARM_Processor_System_0__slave_hp0_axi_arready ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_arsize = S_AXI_HP0_slave_hp0_axi_arsize ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_arsize = w_net__S_AXI_HP0_slave_hp0_axi_arsize ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_arvalid = S_AXI_HP0_slave_hp0_axi_arvalid ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_arvalid = w_net__S_AXI_HP0_slave_hp0_axi_arvalid ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_awaddr = S_AXI_HP0_slave_hp0_axi_awaddr ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_awaddr = w_net__S_AXI_HP0_slave_hp0_axi_awaddr ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_awburst = S_AXI_HP0_slave_hp0_axi_awburst ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_awburst = w_net__S_AXI_HP0_slave_hp0_axi_awburst ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_awcache = S_AXI_HP0_slave_hp0_axi_awcache ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_awcache = w_net__S_AXI_HP0_slave_hp0_axi_awcache ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_awid = S_AXI_HP0_slave_hp0_axi_awid ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_awid = w_net__S_AXI_HP0_slave_hp0_axi_awid ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_awlen = S_AXI_HP0_slave_hp0_axi_awlen ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_awlen = w_net__S_AXI_HP0_slave_hp0_axi_awlen ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_awlock = S_AXI_HP0_slave_hp0_axi_awlock ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_awlock = w_net__S_AXI_HP0_slave_hp0_axi_awlock ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_awprot = S_AXI_HP0_slave_hp0_axi_awprot ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_awprot = w_net__S_AXI_HP0_slave_hp0_axi_awprot ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_awqos = S_AXI_HP0_slave_hp0_axi_awqos ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_awqos = w_net__S_AXI_HP0_slave_hp0_axi_awqos ;

    assign w_net__ARM_Processor_System_0__slave_hp0_axi_awready = w_port__ARM_Processor_System_0__slave_hp0_axi_awready ;
    assign S_AXI_HP0_slave_hp0_axi_awready = w_net__ARM_Processor_System_0__slave_hp0_axi_awready ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_awsize = S_AXI_HP0_slave_hp0_axi_awsize ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_awsize = w_net__S_AXI_HP0_slave_hp0_axi_awsize ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_awvalid = S_AXI_HP0_slave_hp0_axi_awvalid ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_awvalid = w_net__S_AXI_HP0_slave_hp0_axi_awvalid ;

    assign w_net__ARM_Processor_System_0__slave_hp0_axi_bid = w_port__ARM_Processor_System_0__slave_hp0_axi_bid ;
    assign S_AXI_HP0_slave_hp0_axi_bid = w_net__ARM_Processor_System_0__slave_hp0_axi_bid ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_bready = S_AXI_HP0_slave_hp0_axi_bready ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_bready = w_net__S_AXI_HP0_slave_hp0_axi_bready ;

    assign w_net__ARM_Processor_System_0__slave_hp0_axi_bresp = w_port__ARM_Processor_System_0__slave_hp0_axi_bresp ;
    assign S_AXI_HP0_slave_hp0_axi_bresp = w_net__ARM_Processor_System_0__slave_hp0_axi_bresp ;

    assign w_net__ARM_Processor_System_0__slave_hp0_axi_bvalid = w_port__ARM_Processor_System_0__slave_hp0_axi_bvalid ;
    assign S_AXI_HP0_slave_hp0_axi_bvalid = w_net__ARM_Processor_System_0__slave_hp0_axi_bvalid ;

    assign w_net__ARM_Processor_System_0__slave_hp0_axi_rdata = w_port__ARM_Processor_System_0__slave_hp0_axi_rdata ;
    assign S_AXI_HP0_slave_hp0_axi_rdata = w_net__ARM_Processor_System_0__slave_hp0_axi_rdata ;

    assign w_net__ARM_Processor_System_0__slave_hp0_axi_rid = w_port__ARM_Processor_System_0__slave_hp0_axi_rid ;
    assign S_AXI_HP0_slave_hp0_axi_rid = w_net__ARM_Processor_System_0__slave_hp0_axi_rid ;

    assign w_net__ARM_Processor_System_0__slave_hp0_axi_rlast = w_port__ARM_Processor_System_0__slave_hp0_axi_rlast ;
    assign S_AXI_HP0_slave_hp0_axi_rlast = w_net__ARM_Processor_System_0__slave_hp0_axi_rlast ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_rready = S_AXI_HP0_slave_hp0_axi_rready ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_rready = w_net__S_AXI_HP0_slave_hp0_axi_rready ;

    assign w_net__ARM_Processor_System_0__slave_hp0_axi_rresp = w_port__ARM_Processor_System_0__slave_hp0_axi_rresp ;
    assign S_AXI_HP0_slave_hp0_axi_rresp = w_net__ARM_Processor_System_0__slave_hp0_axi_rresp ;

    assign w_net__ARM_Processor_System_0__slave_hp0_axi_rvalid = w_port__ARM_Processor_System_0__slave_hp0_axi_rvalid ;
    assign S_AXI_HP0_slave_hp0_axi_rvalid = w_net__ARM_Processor_System_0__slave_hp0_axi_rvalid ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_wdata = S_AXI_HP0_slave_hp0_axi_wdata ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_wdata = w_net__S_AXI_HP0_slave_hp0_axi_wdata ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_wlast = S_AXI_HP0_slave_hp0_axi_wlast ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_wlast = w_net__S_AXI_HP0_slave_hp0_axi_wlast ;

    assign w_net__ARM_Processor_System_0__slave_hp0_axi_wready = w_port__ARM_Processor_System_0__slave_hp0_axi_wready ;
    assign S_AXI_HP0_slave_hp0_axi_wready = w_net__ARM_Processor_System_0__slave_hp0_axi_wready ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_wstrb = S_AXI_HP0_slave_hp0_axi_wstrb ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_wstrb = w_net__S_AXI_HP0_slave_hp0_axi_wstrb ;

    assign w_net__S_AXI_HP0_slave_hp0_axi_wvalid = S_AXI_HP0_slave_hp0_axi_wvalid ;
    assign w_port__ARM_Processor_System_0__slave_hp0_axi_wvalid = w_net__S_AXI_HP0_slave_hp0_axi_wvalid ;

    // DR1_LOGIC_IOTRIBUF SPI0_spi0_sclk_DR1_LOGIC_IOTRIBUF_0 (  .o(w_port__ARM_Processor_System_0__spi0_sclk_in)
    //                                                         , .i(w_port__ARM_Processor_System_0__spi0_sclk_out)
    //                                                         , .t(~w_port__ARM_Processor_System_0__spi0_sclk_oe)
    //                                                         , .io(SPI0_spi0_sclk_io) );

    // DR1_LOGIC_IOTRIBUF SPI0_spi0_miso_DR1_LOGIC_IOTRIBUF_0 (  .o(w_port__ARM_Processor_System_0__spi0_miso_in)
    //                                                         , .i(w_port__ARM_Processor_System_0__spi0_miso_out)
    //                                                         , .t(~w_port__ARM_Processor_System_0__spi0_miso_oe)
    //                                                         , .io(SPI0_spi0_miso_io) );

    // DR1_LOGIC_IOTRIBUF SPI0_spi0_mosi_DR1_LOGIC_IOTRIBUF_0 (  .o(w_port__ARM_Processor_System_0__spi0_mosi_in)
    //                                                         , .i(w_port__ARM_Processor_System_0__spi0_mosi_out)
    //                                                         , .t(~w_port__ARM_Processor_System_0__spi0_mosi_oe)
    //                                                         , .io(SPI0_spi0_mosi_io) );

    // DR1_LOGIC_IOTRIBUF SPI0_spi0_ss_0_DR1_LOGIC_IOTRIBUF_0 (  .o(w_port__ARM_Processor_System_0__spi0_ss_0_in)
    //                                                         , .i(w_port__ARM_Processor_System_0__spi0_ss_0_out)
    //                                                         , .t(~w_port__ARM_Processor_System_0__spi0_ss_0_oe)
    //                                                         , .io(SPI0_spi0_ss_0_io) );
    // ===== SCLK =====
    assign SPI0_spi0_sclk_out = w_port__ARM_Processor_System_0__spi0_sclk_out;
    assign SPI0_spi0_sclk_oe  = w_port__ARM_Processor_System_0__spi0_sclk_oe;
    assign w_port__ARM_Processor_System_0__spi0_sclk_in = SPI0_spi0_sclk_in;

    // ===== MISO =====
    assign SPI0_spi0_miso_out = w_port__ARM_Processor_System_0__spi0_miso_out;
    assign SPI0_spi0_miso_oe  = w_port__ARM_Processor_System_0__spi0_miso_oe;
    assign w_port__ARM_Processor_System_0__spi0_miso_in = SPI0_spi0_miso_in;

    // ===== MOSI =====
    assign SPI0_spi0_mosi_out = w_port__ARM_Processor_System_0__spi0_mosi_out;
    assign SPI0_spi0_mosi_oe  = w_port__ARM_Processor_System_0__spi0_mosi_oe;
    assign w_port__ARM_Processor_System_0__spi0_mosi_in = SPI0_spi0_mosi_in;

    // ===== SS0 =====
    assign SPI0_spi0_ss_0_out = w_port__ARM_Processor_System_0__spi0_ss_0_out;
    assign SPI0_spi0_ss_0_oe  = w_port__ARM_Processor_System_0__spi0_ss_0_oe;
    assign w_port__ARM_Processor_System_0__spi0_ss_0_in = SPI0_spi0_ss_0_in;

    design_0_ARM_Processor_System_0 ARM_Processor_System_0 ( 
                                                              .slave_hp0_axi_araddr(w_port__ARM_Processor_System_0__slave_hp0_axi_araddr)
                                                            , .slave_hp0_axi_arburst(w_port__ARM_Processor_System_0__slave_hp0_axi_arburst)
                                                            , .slave_hp0_axi_arcache(w_port__ARM_Processor_System_0__slave_hp0_axi_arcache)
                                                            , .slave_hp0_axi_arid(w_port__ARM_Processor_System_0__slave_hp0_axi_arid)
                                                            , .slave_hp0_axi_arlen(w_port__ARM_Processor_System_0__slave_hp0_axi_arlen)
                                                            , .slave_hp0_axi_arlock(w_port__ARM_Processor_System_0__slave_hp0_axi_arlock)
                                                            , .slave_hp0_axi_arprot(w_port__ARM_Processor_System_0__slave_hp0_axi_arprot)
                                                            , .slave_hp0_axi_arqos(w_port__ARM_Processor_System_0__slave_hp0_axi_arqos)
                                                            , .slave_hp0_axi_arready(w_port__ARM_Processor_System_0__slave_hp0_axi_arready)
                                                            , .slave_hp0_axi_arsize(w_port__ARM_Processor_System_0__slave_hp0_axi_arsize)
                                                            , .slave_hp0_axi_arvalid(w_port__ARM_Processor_System_0__slave_hp0_axi_arvalid)
                                                            , .slave_hp0_axi_awaddr(w_port__ARM_Processor_System_0__slave_hp0_axi_awaddr)
                                                            , .slave_hp0_axi_awburst(w_port__ARM_Processor_System_0__slave_hp0_axi_awburst)
                                                            , .slave_hp0_axi_awcache(w_port__ARM_Processor_System_0__slave_hp0_axi_awcache)
                                                            , .slave_hp0_axi_awid(w_port__ARM_Processor_System_0__slave_hp0_axi_awid)
                                                            , .slave_hp0_axi_awlen(w_port__ARM_Processor_System_0__slave_hp0_axi_awlen)
                                                            , .slave_hp0_axi_awlock(w_port__ARM_Processor_System_0__slave_hp0_axi_awlock)
                                                            , .slave_hp0_axi_awprot(w_port__ARM_Processor_System_0__slave_hp0_axi_awprot)
                                                            , .slave_hp0_axi_awqos(w_port__ARM_Processor_System_0__slave_hp0_axi_awqos)
                                                            , .slave_hp0_axi_awready(w_port__ARM_Processor_System_0__slave_hp0_axi_awready)
                                                            , .slave_hp0_axi_awsize(w_port__ARM_Processor_System_0__slave_hp0_axi_awsize)
                                                            , .slave_hp0_axi_awvalid(w_port__ARM_Processor_System_0__slave_hp0_axi_awvalid)
                                                            , .slave_hp0_axi_bid(w_port__ARM_Processor_System_0__slave_hp0_axi_bid)
                                                            , .slave_hp0_axi_bready(w_port__ARM_Processor_System_0__slave_hp0_axi_bready)
                                                            , .slave_hp0_axi_bresp(w_port__ARM_Processor_System_0__slave_hp0_axi_bresp)
                                                            , .slave_hp0_axi_bvalid(w_port__ARM_Processor_System_0__slave_hp0_axi_bvalid)
                                                            , .slave_hp0_axi_rdata(w_port__ARM_Processor_System_0__slave_hp0_axi_rdata)
                                                            , .slave_hp0_axi_rid(w_port__ARM_Processor_System_0__slave_hp0_axi_rid)
                                                            , .slave_hp0_axi_rlast(w_port__ARM_Processor_System_0__slave_hp0_axi_rlast)
                                                            , .slave_hp0_axi_rready(w_port__ARM_Processor_System_0__slave_hp0_axi_rready)
                                                            , .slave_hp0_axi_rresp(w_port__ARM_Processor_System_0__slave_hp0_axi_rresp)
                                                            , .slave_hp0_axi_rvalid(w_port__ARM_Processor_System_0__slave_hp0_axi_rvalid)
                                                            , .slave_hp0_axi_wdata(w_port__ARM_Processor_System_0__slave_hp0_axi_wdata)
                                                            , .slave_hp0_axi_wlast(w_port__ARM_Processor_System_0__slave_hp0_axi_wlast)
                                                            , .slave_hp0_axi_wready(w_port__ARM_Processor_System_0__slave_hp0_axi_wready)
                                                            , .slave_hp0_axi_wstrb(w_port__ARM_Processor_System_0__slave_hp0_axi_wstrb)
                                                            , .slave_hp0_axi_wvalid(w_port__ARM_Processor_System_0__slave_hp0_axi_wvalid)
                                                            , .slave_hp0_axi_aclk(w_port__ARM_Processor_System_0__slave_hp0_axi_aclk)
                                                            , .master_gp0_axi_aclk(w_port__ARM_Processor_System_0__master_gp0_axi_aclk)
                                                            , .tc0_clk0_in(1'b0)
                                                            , .master_gp0_axi_araddr()
                                                            , .master_gp0_axi_arburst()
                                                            , .master_gp0_axi_arcache()
                                                            , .master_gp0_axi_arid()
                                                            , .master_gp0_axi_arlen()
                                                            , .master_gp0_axi_arlock()
                                                            , .master_gp0_axi_arprot()
                                                            , .master_gp0_axi_arready(1'b0)
                                                            , .master_gp0_axi_arsize()
                                                            , .master_gp0_axi_arvalid()
                                                            , .master_gp0_axi_awaddr()
                                                            , .master_gp0_axi_awburst()
                                                            , .master_gp0_axi_awcache()
                                                            , .master_gp0_axi_awid()
                                                            , .master_gp0_axi_awlen()
                                                            , .master_gp0_axi_awlock()
                                                            , .master_gp0_axi_awprot()
                                                            , .master_gp0_axi_awready(1'b0)
                                                            , .master_gp0_axi_awsize()
                                                            , .master_gp0_axi_awvalid()
                                                            , .master_gp0_axi_bid(12'b0)
                                                            , .master_gp0_axi_bready()
                                                            , .master_gp0_axi_bresp(2'b0)
                                                            , .master_gp0_axi_bvalid(1'b0)
                                                            , .master_gp0_axi_rdata(32'b0)
                                                            , .master_gp0_axi_rid(12'b0)
                                                            , .master_gp0_axi_rlast(1'b0)
                                                            , .master_gp0_axi_rready()
                                                            , .master_gp0_axi_rresp(2'b0)
                                                            , .master_gp0_axi_rvalid(1'b0)
                                                            , .master_gp0_axi_wdata()
                                                            , .master_gp0_axi_wlast()
                                                            , .master_gp0_axi_wready(1'b0)
                                                            , .master_gp0_axi_wstrb()
                                                            , .master_gp0_axi_wvalid()
                                                            , .spi0_sclk_in(w_port__ARM_Processor_System_0__spi0_sclk_in)
                                                            , .spi0_sclk_oe(w_port__ARM_Processor_System_0__spi0_sclk_oe)
                                                            , .spi0_sclk_out(w_port__ARM_Processor_System_0__spi0_sclk_out)
                                                            , .spi0_miso_in(w_port__ARM_Processor_System_0__spi0_miso_in)
                                                            , .spi0_miso_oe(w_port__ARM_Processor_System_0__spi0_miso_oe)
                                                            , .spi0_miso_out(w_port__ARM_Processor_System_0__spi0_miso_out)
                                                            , .spi0_mosi_in(w_port__ARM_Processor_System_0__spi0_mosi_in)
                                                            , .spi0_mosi_oe(w_port__ARM_Processor_System_0__spi0_mosi_oe)
                                                            , .spi0_mosi_out(w_port__ARM_Processor_System_0__spi0_mosi_out)
                                                            , .spi0_ss_0_in(w_port__ARM_Processor_System_0__spi0_ss_0_in)
                                                            , .spi0_ss_0_oe(w_port__ARM_Processor_System_0__spi0_ss_0_oe)
                                                            , .spi0_ss_0_out(w_port__ARM_Processor_System_0__spi0_ss_0_out)
                                                            , .spi0_ss_1_out(w_port__ARM_Processor_System_0__spi0_ss_1_out)
                                                            , .spi0_ss_2_out(w_port__ARM_Processor_System_0__spi0_ss_2_out)
                                                            , .spi1_sclk_in(1'b0)
                                                            , .spi1_sclk_oe()
                                                            , .spi1_sclk_out()
                                                            , .spi1_miso_in(1'b0)
                                                            , .spi1_miso_oe()
                                                            , .spi1_miso_out()
                                                            , .spi1_mosi_in(1'b0)
                                                            , .spi1_mosi_oe()
                                                            , .spi1_mosi_out()
                                                            , .spi1_ss_0_in(1'b0)
                                                            , .spi1_ss_0_oe()
                                                            , .spi1_ss_0_out()
                                                            , .spi1_ss_1_out()
                                                            , .spi1_ss_2_out()
                                                            , .tc0_clk1_in(1'b0)
                                                            , .tc0_clk2_in(1'b0)
                                                            , .tc0_wave1_out()
                                                            , .tc0_wave2_out()
                                                            , .tc0_wave0_out()
                                                            , .p2f_rst0_n(w_port__ARM_Processor_System_0__p2f_rst0_n)
                                                            , .p2f_clk3(w_port__ARM_Processor_System_0__p2f_clk3)
                                                            , .p2f_clk2(w_port__ARM_Processor_System_0__p2f_clk2)
                                                            , .p2f_clk1(w_port__ARM_Processor_System_0__p2f_clk1)
                                                            , .p2f_clk0(w_port__ARM_Processor_System_0__p2f_clk0) );

    design_0_Processor_System_Reset_0 Processor_System_Reset_0 ( 
                                                                  .clk(w_port__Processor_System_Reset_0__clk)
                                                                , .external_reset(w_port__Processor_System_Reset_0__external_reset)
                                                                , .aux_rst(1'b0)
                                                                , .system_rst(1'b0)
                                                                , .pll_locked(w_port__Processor_System_Reset_0__pll_locked)
                                                                , .soc_reset()
                                                                , .bus_reset()
                                                                , .peripheral_reset()
                                                                , .interconnect_aresetn()
                                                                , .peripheral_aresetn(w_port__Processor_System_Reset_0__peripheral_aresetn) );

    design_0_PLL_0 PLL_0 ( 
                            .refclk(w_port__PLL_0__refclk)
                          , .clk0_out(w_port__PLL_0__clk0_out)
                          , .lock(w_port__PLL_0__lock) );

endmodule
