`timescale 1ns / 1ps
module Burst_Control1(
input                   I_sys_clk          ,
input                   I_reset_n          ,
 
input                   I_MM_wr_pulse      ,
input                   I_MM_rd_pulse      ,
input         [31:0]    I_MM_address       ,
input         [31:0]    I_MM_write_data    ,
output        [31:0]    O_MM_read_data     ,
    
input                   I_burst_rx_control ,
input        [1:0]      I_trig_restart     ,
input        [31:0]     I_HP0_Address_tx   ,   //DDR--->DAC   Read  Process
input        [31:0]     I_HP0_Address_rx   ,   //ADC--->DDR   Write Process
input        [ 7:0]     I_burst_len        ,                 
input        [31:0]     I_wr_len_tx        ,
input        [31:0]     I_wr_len_rx        ,

output                  O_adc_read_en      ,
input         [63:0]    I_adc_data         ,
input                   I_adc_data_en      ,
    
output    reg [63:0]    O_dac_data         ,
output    reg           O_dac_data_en      ,
   
input         [10:0]    I_adc_unread_count ,
input         [10:0]    I_dac_unwrite_count,  

output        [31:0]    O_S00_AXI_araddr   ,      
output        [1:0]     O_S00_AXI_arburst  ,           
output        [3:0]     O_S00_AXI_arcache  ,           
output        [5:0]     O_S00_AXI_arid     ,        
output        [3:0]     O_S00_AXI_arlen    ,         
output        [1:0]     O_S00_AXI_arlock   ,          
output        [2:0]     O_S00_AXI_arprot   ,          
output        [3:0]     O_S00_AXI_arqos    ,         
input                   I_S00_AXI_arready  ,           
output        [3:0]     O_S00_AXI_arregion ,            
output        [2:0]     O_S00_AXI_arsize   ,          
output        [0:0]     O_S00_AXI_aruser   ,          
output                  O_S00_AXI_arvalid  ,      
     
output        [31:0]    O_S00_AXI_awaddr   ,          
output        [1:0]     O_S00_AXI_awburst  ,           
output        [3:0]     O_S00_AXI_awcache  ,           
output        [5:0]     O_S00_AXI_awid     ,        
output        [3:0]     O_S00_AXI_awlen    ,         
output        [1:0]     O_S00_AXI_awlock   ,          
output        [2:0]     O_S00_AXI_awprot   ,          
output        [3:0]     O_S00_AXI_awqos    ,         
input                   I_S00_AXI_awready  ,           
output        [3:0]     O_S00_AXI_awregion ,            
output        [2:0]     O_S00_AXI_awsize   ,          
output        [0:0]     O_S00_AXI_awuser   ,          
output                  O_S00_AXI_awvalid  ,  
                  
input         [5:0]     I_S00_AXI_bid      ,       
output                  O_S00_AXI_bready   ,          
input         [1:0]     I_S00_AXI_bresp    ,         
input                   I_S00_AXI_bvalid   ,     
     
input         [63:0]    I_S00_AXI_rdata    ,         
input         [5:0]     I_S00_AXI_rid      ,       
input                   I_S00_AXI_rlast    ,         
output                  O_S00_AXI_rready   ,          
input         [1:0]     I_S00_AXI_rresp    ,         
input         [0:0]     I_S00_AXI_ruser    ,         
input                   I_S00_AXI_rvalid   , 
     
output        [63:0]    O_S00_AXI_wdata    ,         
output        [5:0]     O_S00_AXI_wid      ,  
output                  O_S00_AXI_wlast    ,         
input                   I_S00_AXI_wready   ,          
output        [7:0]     O_S00_AXI_wstrb    ,         
output        [0:0]     O_S00_AXI_wuser    ,         
output                  O_S00_AXI_wvalid   ,

output        [8:0]     O_current_state
    );

    reg           S_reset_n_temp ;
    reg           S_reset_n ;
    reg   [31:0]  S_axi_araddr  ;
    reg           S_axi_arvalid ;
    wire          S_axi_arready ;

    wire  [63:0]  S_axi_wdata   ;
    wire  [ 7:0]  S_axi_wstrb   ;
    wire          S_axi_wvalid  ;
    wire          S_axi_wlast   ;
    wire          S_axi_wready  ;

    reg   [3:0]   S_bresp_ok_cnt  ;
    reg           S_axi_bready  ;
    wire  [1:0]   S_axi_bresp   ;
    wire          S_axi_bvalid  ;


    reg   [ 3:0]  S_wr_addr_cnt  ;
    reg   [31:0]  S_axi_awaddr  ;
    reg           S_axi_awvalid ;
    wire          S_axi_awready ;

    reg           S_axi_rready  ;
    wire  [63:0]  S_axi_rdata   ;
    wire          S_axi_rlast   ;
    wire   [1:0]  S_axi_rresp   ; 
    wire          S_axi_rvalid  ; 

    reg   [1:0]   S_axi_bresp_lt;
    reg   [1:0]   S_axi_rresp_lt;

    assign     O_S00_AXI_arburst  = 2'h1; 
    assign     O_S00_AXI_arlen    = I_burst_len[3:0]; 
    assign     O_S00_AXI_arsize   = 3'h3;  
    assign     O_S00_AXI_arcache  = I_burst_len[7:4];   
    assign     O_S00_AXI_arid     = 6'd0;   // 
    assign     O_S00_AXI_arlock   = 2'b0;   //
    assign     O_S00_AXI_arprot   = 3'h0;   //
    assign     O_S00_AXI_arqos    = 4'h0;   //
    assign     O_S00_AXI_arregion = 4'b0;   //
    assign     O_S00_AXI_aruser   = 1'b1;   //

    assign     O_S00_AXI_awburst  = 2'h1; 
    assign     O_S00_AXI_awlen    = I_burst_len[3:0]; 
    assign     O_S00_AXI_awsize   = 3'h3;  
    assign     O_S00_AXI_awcache  = I_burst_len[7:4];   
    assign     O_S00_AXI_awid     = 6'd0;   // 
    assign     O_S00_AXI_awlock   = 2'b0;   //
    assign     O_S00_AXI_awprot   = 3'h0;   //
    assign     O_S00_AXI_awqos    = 4'h0;   //
    assign     O_S00_AXI_awregion = 4'b0;   //
    assign     O_S00_AXI_awuser   = 1'b1;   //

    assign     O_S00_AXI_wid      = 6'd0;   // 
    assign     O_S00_AXI_wuser    = 1'b0;   


    assign     O_S00_AXI_araddr   = S_axi_araddr      ;            
    assign     S_axi_arready      = I_S00_AXI_arready ;                     
    assign     O_S00_AXI_arvalid  = S_axi_arvalid     ;  

    assign     O_S00_AXI_wdata    = S_axi_wdata       ;
    assign     O_S00_AXI_wlast    = S_axi_wlast       ;
    assign     S_axi_wready       = I_S00_AXI_wready  ;
    assign     O_S00_AXI_wstrb    = S_axi_wstrb       ;
    assign     O_S00_AXI_wvalid   = S_axi_wvalid      ;

    assign     O_S00_AXI_bready   = S_axi_bready      ;
    assign     S_axi_bresp        = I_S00_AXI_bresp   ;
    assign     S_axi_bvalid       = I_S00_AXI_bvalid  ;

    assign     O_S00_AXI_awaddr   = S_axi_awaddr      ;            
    assign     S_axi_awready      = I_S00_AXI_awready ;                     
    assign     O_S00_AXI_awvalid  = S_axi_awvalid     ;   

    assign     S_axi_rdata        = I_S00_AXI_rdata   ;  
    assign     S_axi_rlast        = I_S00_AXI_rlast   ;
    assign     O_S00_AXI_rready   = S_axi_rready      ;
    assign     S_axi_rresp        = I_S00_AXI_rresp   ;  
    assign     S_axi_rvalid       = I_S00_AXI_rvalid  ;
  

    parameter   INIT        = 8'b00000001;   
    parameter   IDLE        = 8'b00000010;   
    parameter   WADDRESS    = 8'b00000100;           
    parameter   WDATA       = 8'b00001000;           
    parameter   BRESP       = 8'b00010000;  
    parameter   RADDRESS    = 8'b00100000;           
    parameter   RDATA       = 8'b01000000;     
    parameter   BEND        = 8'b10000000;  


reg    [7:0]    S_next_state              ;
reg    [7:0]    S_current_state           ;
reg    [7:0]    S_current_state_d1        ;

wire            S_rx_data_ready           ;
wire            S_tx_data_ready           ;

reg    [7:0]    S_rx_burst_counter        ;
reg    [7:0]    S_tx_burst_counter        ;
wire            S_rx_burst_finish         ;
wire            S_tx_burst_finish         ;

reg    [31:0]   S_rx_burst_all_counter    ;
reg    [31:0]   S_tx_burst_all_counter    ;

reg             S_get_data_error          ;

reg             S_wr_once_finish          ;
reg             S_wr_trig_restart_dly     ;

reg             S_adc_read_first          ;   
reg             S_adc_read_en             ; 
reg             S_w_handshake_d           ;

    always @(posedge I_sys_clk )
    begin
        if(~I_reset_n)
            S_reset_n_temp   <= 1'b0 ;
        else if((S_current_state == INIT) | (S_current_state == IDLE))
            S_reset_n_temp   <= I_reset_n ;
        else
            S_reset_n_temp   <= S_reset_n_temp;
    end
    
    always @(posedge I_sys_clk )
    begin
        if((S_current_state == INIT) | (S_current_state == IDLE))
            S_reset_n   <= S_reset_n_temp ;
        else
            S_reset_n   <= S_reset_n;
    end
    
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_rx_burst_counter   <= 8'h0 ;
        else if((S_current_state == INIT) | (S_current_state == IDLE) | (S_current_state == BEND))
            S_rx_burst_counter   <= 8'h0 ;
        else if((S_current_state == WDATA) & S_axi_wvalid & S_axi_wready)
            S_rx_burst_counter   <= S_rx_burst_counter + 1'b1;
        else
            S_rx_burst_counter   <= S_rx_burst_counter;
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_tx_burst_counter   <= 8'h0 ;
        else if((S_current_state == INIT) | (S_current_state == IDLE) | (S_current_state == BEND))
            S_tx_burst_counter   <= 8'h0 ;
        else if((S_current_state == RDATA) & S_axi_rvalid & S_axi_rready)
            S_tx_burst_counter   <= S_tx_burst_counter + 1'b1;
        else
            S_tx_burst_counter   <= S_tx_burst_counter;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_rx_burst_all_counter   <= 32'h0 ;
        else if(S_current_state == INIT)
            S_rx_burst_all_counter   <= 32'h0 ;
        else if((S_current_state == WDATA) & S_axi_wvalid & S_axi_wready) 
            S_rx_burst_all_counter   <= S_rx_burst_all_counter + 1'b1;
        else if((S_current_state == BEND) & (S_rx_burst_all_counter == I_wr_len_rx))
            S_rx_burst_all_counter   <= 32'h0 ;
        else
            S_rx_burst_all_counter   <= S_rx_burst_all_counter;
    end
    
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_tx_burst_all_counter   <= 32'h0 ;
        else if(S_current_state == INIT)
            S_tx_burst_all_counter   <= 32'h0 ;
        else if((S_current_state == RDATA) & S_axi_rvalid & S_axi_rready)
            S_tx_burst_all_counter   <= S_tx_burst_all_counter + 1'b1;
        else if((S_current_state == BEND) & (S_tx_burst_all_counter == I_wr_len_tx))
            S_tx_burst_all_counter   <= 32'h0 ;
        else
            S_tx_burst_all_counter   <= S_tx_burst_all_counter;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_trig_restart_dly <= 1'b0;
        else
            S_wr_trig_restart_dly <= I_trig_restart[0];
    end
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_wr_once_finish <= 1'b0;
        else if(I_trig_restart[0] & ~S_wr_trig_restart_dly) 
            S_wr_once_finish <= 1'b0;
        else if((S_current_state == BEND) & (S_rx_burst_all_counter == I_wr_len_rx) & ~I_burst_rx_control)
        //else if((S_current_state == BEND) & (S_tx_burst_all_counter == I_wr_len_tx))
            S_wr_once_finish <= 1'b1;  
        else
            S_wr_once_finish <= S_wr_once_finish;
    end

    assign          S_rx_data_ready    = (I_adc_unread_count    >= 11'd140   );
    assign          S_tx_data_ready    = (I_dac_unwrite_count   <= 11'd1800 );
    assign          S_rx_burst_finish  = (S_rx_burst_counter[6:0]  == {I_burst_len[3:0],3'd7});
    assign          S_tx_burst_finish  = (S_tx_burst_counter[3:0]  == I_burst_len[3:0]);

    always @(posedge I_sys_clk  or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            S_current_state    <= INIT;
            S_current_state_d1 <= INIT;
        end
        else
        begin
            S_current_state    <= S_next_state;
            S_current_state_d1 <= S_current_state;
        end
    end

    always @( * )
    begin
        case (S_current_state)
        INIT :
            if(I_trig_restart[0] | I_trig_restart[1])
                S_next_state <= IDLE;
            else
                S_next_state <= S_current_state;
        IDLE :
        begin
            if(I_trig_restart == 2'b0)
                S_next_state <= INIT;
            else if(I_trig_restart[0] & S_rx_data_ready & ~S_wr_once_finish)
                S_next_state <= WADDRESS;
            else if(I_trig_restart[1] & S_tx_data_ready)
                S_next_state <= RADDRESS;
            else
                S_next_state <= S_current_state;
        end
        WADDRESS :
        begin
            if(S_axi_awvalid & S_axi_awready & (S_wr_addr_cnt == 4'd8))
                S_next_state <= WDATA ;
            else
                S_next_state <= S_current_state;
        end
        RADDRESS :
        begin
            if(S_axi_arvalid & S_axi_arready)
                S_next_state <= RDATA ;
            else
                S_next_state <= S_current_state;
        end
        WDATA :
        begin
            if(S_rx_burst_finish & S_axi_wvalid & S_axi_wready)
                S_next_state <= BRESP ;
            else
                S_next_state <= S_current_state;
        end
        BRESP :
        begin
            if(S_axi_bvalid & S_axi_bready & (S_bresp_ok_cnt == 4'd7))
                S_next_state <= BEND ;
            else
                S_next_state <= S_current_state;
        end
        RDATA :
        begin
            //if(S_tx_burst_finish & S_axi_rvalid & S_axi_rready & S_axi_rlast)
            if(S_tx_burst_finish & S_axi_rvalid & S_axi_rready)
                S_next_state <= BEND ;
            else
                S_next_state <= S_current_state;
        end
        BEND :
        begin
            S_next_state <= IDLE;
        end
        default  :
        begin
            if(I_trig_restart[0] | I_trig_restart[1])
                S_next_state <= IDLE;
            else
                S_next_state <= S_current_state;
        end
        endcase
    end
    //===============================状态机控制=========================================================================
    //===============================状态机控制=========================================================================
    //===============================状态机控制=========================================================================
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n) begin
            S_wr_addr_cnt   <= 4'b0;
        end else if(S_current_state == IDLE) begin
            S_wr_addr_cnt   <= 4'b0;
        end else if((S_current_state == WADDRESS) & S_axi_awready) begin
            S_wr_addr_cnt   <= S_wr_addr_cnt + 1'b1;
        end else  begin
            S_wr_addr_cnt   <= S_wr_addr_cnt;
        end
    end
    
    //Write Address Process
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            S_axi_awvalid   <= 1'b0 ;
            S_axi_awaddr    <= 32'b0;
        end
        else if(S_current_state == INIT)
        begin
            S_axi_awvalid   <= 1'b0;
            S_axi_awaddr    <= I_HP0_Address_rx;
        end
        else if(S_axi_awvalid & S_axi_awready &(S_wr_addr_cnt == 4'd8))
        begin
            S_axi_awvalid   <= 1'b0;
            S_axi_awaddr    <= S_axi_awaddr;
        end
        else if((S_current_state == WADDRESS) & S_axi_awready)
        begin
            S_axi_awvalid   <= 1'b1;
            if(S_wr_addr_cnt == 4'd0)
                S_axi_awaddr    <= S_axi_awaddr ;
            else
                S_axi_awaddr    <= S_axi_awaddr + {25'b0,I_burst_len[3:0],3'b0} + 32'd8;
        end
        else if((S_current_state == BEND) & (S_current_state_d1 == BRESP))
        begin
            if(S_rx_burst_all_counter == I_wr_len_rx)
            begin
                S_axi_awvalid   <= 1'b0;
                S_axi_awaddr    <= I_HP0_Address_rx;
            end
            else
            begin
                S_axi_awvalid   <= 1'b0;
                S_axi_awaddr    <= S_axi_awaddr + {25'b0,I_burst_len[3:0],3'b0} + 32'd8;
            end
        end
        else
        begin
            S_axi_awvalid   <= S_axi_awvalid;
            S_axi_awaddr    <= S_axi_awaddr;
        end
    end

    //Write DATA Process
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_adc_read_en   <= 1'h0 ;
        else if(I_trig_restart[0] & ~S_wr_trig_restart_dly) 
            S_adc_read_en   <= 1'h0 ;
        else if((S_current_state == WADDRESS) & S_adc_read_first)
            if(~S_adc_read_en)
                S_adc_read_en   <= 1'h1 ;
            else
                S_adc_read_en   <= 1'h0 ;
        else
            S_adc_read_en   <= 1'h0 ;
    end

    // Align FIFO read request with the previous-cycle AXI W-channel handshake.
    // This removes the direct combinational arc from I_S00_AXI_wready to O_adc_read_en.
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_w_handshake_d <= 1'b0;
        else
            S_w_handshake_d <= (S_current_state == WDATA) & S_axi_wvalid & S_axi_wready;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_adc_read_first   <= 1'h0 ;
        else if(I_trig_restart[0] & ~S_wr_trig_restart_dly) 
            S_adc_read_first   <= 1'h1 ;
        else if(S_adc_read_first & S_adc_read_en)
            S_adc_read_first   <= 1'h0 ;
        else
            S_adc_read_first   <= S_adc_read_first;
    end
    
    assign  O_adc_read_en = S_w_handshake_d | S_adc_read_en;
    assign  S_axi_wvalid  = (S_current_state == WDATA);
    assign  S_axi_wdata   = I_adc_data;
    assign  S_axi_wstrb   = 8'hFF;
    assign  S_axi_wlast   = (S_rx_burst_counter[3:0] == I_burst_len[3:0]);

    //Get Write Response
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_axi_bready   <= 1'h0 ;
        else if(S_axi_bready & S_axi_bvalid)
            S_axi_bready   <= 1'h0 ;
        else if(S_current_state == BRESP)
            //S_axi_bready   <= 1'h1 ;
            S_axi_bready   <= S_axi_bvalid ;
        else
            S_axi_bready   <= 1'h0 ;
    end

    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_bresp_ok_cnt   <= 4'h0 ;
        else if(S_current_state == IDLE)
            S_bresp_ok_cnt   <= 4'h0 ;
        else if((S_axi_bready == 1'b1) && (I_S00_AXI_bresp == 2'b00))
            S_bresp_ok_cnt   <= S_bresp_ok_cnt + 4'h1 ;
    end
        
    //Read Address Process
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            S_axi_arvalid   <= 1'b0 ;
            S_axi_araddr    <= 32'b0;
        end
        else if(S_current_state == INIT)
        begin
            S_axi_arvalid   <= 1'b0;
            S_axi_araddr    <= I_HP0_Address_tx;
        end
        else if(S_axi_arvalid & S_axi_arready)
        begin
            S_axi_arvalid   <= 1'b0;
            S_axi_araddr    <= S_axi_araddr;
        end
        else if(S_current_state == RADDRESS)  
        begin
            S_axi_arvalid   <= 1'b1;
            S_axi_araddr    <= S_axi_araddr;
        end
        else if((S_current_state == BEND) & (S_current_state_d1 == RDATA))
        begin
            if(S_tx_burst_all_counter == I_wr_len_tx)
            begin
                S_axi_arvalid   <= 1'b0;
                S_axi_araddr    <= I_HP0_Address_tx;
            end
            else
            begin
                S_axi_arvalid   <= 1'b0;
                S_axi_araddr    <= S_axi_araddr + {25'b0,I_burst_len[3:0],3'b0} + 32'd8;
            end
        end
        else
        begin
            S_axi_arvalid   <= S_axi_arvalid;
            S_axi_araddr    <= S_axi_araddr;
        end
    end
    
    //Read Address Process
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_axi_rready   <= 1'h0 ;
        else if(S_current_state == RDATA)
            if(~S_tx_burst_finish)
                S_axi_rready <= 1'b1;
            else
                S_axi_rready <= ~S_axi_rvalid;//1'h1 ;
        else
            S_axi_rready   <= 1'h0 ;
    end    

    //Get Data_error  Process
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
            S_get_data_error   <= 1'h0 ;
        else if(S_tx_burst_finish & S_axi_rvalid & S_axi_rready)
            S_get_data_error  <= ~S_axi_rlast ;
        else
            S_get_data_error  <= S_get_data_error ;
    end

    //Send Data
    always @(posedge I_sys_clk or negedge S_reset_n)
    begin
        if(~S_reset_n)
        begin
            O_dac_data    <= 64'b0;
            O_dac_data_en <= 1'b0;
        end
        else if(S_current_state == RDATA)
        begin
            O_dac_data    <= S_axi_rdata;
            O_dac_data_en <= S_axi_rready & S_axi_rvalid;
        end
        else
        begin
            O_dac_data    <= 64'b0;
            O_dac_data_en <= 1'b0;
        end
    end

    assign   O_current_state = {S_wr_once_finish,S_current_state};
endmodule
