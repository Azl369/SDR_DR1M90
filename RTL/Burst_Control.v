`timescale 1ns / 1ps
module Burst_Control(
input                   I_sys_clk          ,
input                   I_reset_n          ,
 
input                   I_MM_wr_pulse      ,
input                   I_MM_rd_pulse      ,
input         [31:0]    I_MM_address       ,
input         [31:0]    I_MM_write_data    ,
output        [31:0]    O_MM_read_data     ,
    
input        [1:0]      I_trig_restart     ,
input        [31:0]     I_HP0_Address_Base ,
input        [ 7:0]     I_burst_len        ,                 
input        [31:0]     I_wr_len           ,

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

output        [7:0]     O_current_state
    );

    reg   [31:0]  S_axi_araddr  ;
    reg           S_axi_arvalid ;
    wire          S_axi_arready ;

    wire  [63:0]  S_axi_wdata   ;
    wire  [ 7:0]  S_axi_wstrb   ;
    wire          S_axi_wvalid  ;
    wire          S_axi_wlast   ;
    wire          S_axi_wready  ;

    reg           S_axi_bready  ;
    wire  [1:0]   S_axi_bresp   ;
    wire          S_axi_bvalid  ;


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
    assign     O_S00_AXI_arcache  = 4'h0;   // 
    assign     O_S00_AXI_arid     = 6'd0;   // 
    assign     O_S00_AXI_arlock   = 2'b0;   //
    assign     O_S00_AXI_arprot   = 3'h0;   //
    assign     O_S00_AXI_arqos    = 4'h0;   //
    assign     O_S00_AXI_arregion = 4'b0;   //
    assign     O_S00_AXI_aruser   = 1'b1;   //

    assign     O_S00_AXI_awburst  = 2'h1; 
    assign     O_S00_AXI_awlen    = I_burst_len[3:0]; 
    assign     O_S00_AXI_awsize   = 3'h3;  
    assign     O_S00_AXI_awcache  = 4'h0;   // 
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
  

    parameter   IDLE        = 8'b00000001;   
    parameter   WADDRESS    = 8'b00000010;           
    parameter   WDATA       = 8'b00000100;           
    parameter   BRESP       = 8'b00001000;  
    parameter   RADDRESS    = 8'b00010000;           
    parameter   RDATA       = 8'b00100000;  
    parameter   REND        = 8'b01000000;     
    parameter   BEND        = 8'b10000000;  


reg    [7:0]    S_next_state              ;
reg    [7:0]    S_current_state           ;
reg    [7:0]    S_current_state_d1        ;

wire            S_write_data_ready        ;
wire            S_read_data_ready         ;

reg    [7:0]    S_write_burst_counter     ;
reg    [7:0]    S_read_burst_counter      ;

wire            S_write_burst_finish      ;
wire            S_read_burst_finish       ;

wire            S_burst_all_finish        ;
reg    [31:0]   S_burst_all_counter       ;

reg             S_get_data_error          ;
reg             S_bresp_alreay_flag       ;

reg             S_wr_once_finish          ;
reg             S_wr_trig_restart_dly     ;


    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
            S_write_burst_counter   <= 8'h0 ;
        else if(S_current_state == IDLE)
            S_write_burst_counter   <= 8'h0 ;
        else if(S_current_state == BRESP)
            S_write_burst_counter   <= 8'h0 ;
        else if((S_current_state == WDATA) & S_axi_wvalid & S_axi_wready)
            S_write_burst_counter   <= S_write_burst_counter + 1'b1;
        else
            S_write_burst_counter   <= S_write_burst_counter;
    end
    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
            S_read_burst_counter   <= 8'h0 ;
        else if(S_current_state == IDLE)
            S_read_burst_counter   <= 8'h0 ;
        else if(S_current_state == REND)
            S_read_burst_counter   <= 8'h0 ;
        else if((S_current_state == RDATA) & S_axi_rvalid & S_axi_rready)
            S_read_burst_counter   <= S_read_burst_counter + 1'b1;
        else
            S_read_burst_counter   <= S_read_burst_counter;
    end
    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
            S_burst_all_counter   <= 32'h0 ;
        else if(S_current_state == IDLE)
            S_burst_all_counter   <= 32'h0 ;
        else if((S_current_state == RDATA) & S_axi_rvalid & S_axi_rready)
            S_burst_all_counter   <= S_burst_all_counter + 1'b1;
        else if((S_current_state == WDATA) & S_axi_wvalid & S_axi_wready) 
            S_burst_all_counter   <= S_burst_all_counter + 1'b1;
        else
            S_burst_all_counter   <= S_burst_all_counter;
    end

    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
            S_bresp_alreay_flag <= 1'b0;
        else if(S_current_state == BRESP) 
            if(S_axi_bvalid & S_axi_bready)
                S_bresp_alreay_flag <= 1'b1;
            else
                S_bresp_alreay_flag <= S_bresp_alreay_flag;
        else
            S_bresp_alreay_flag <= 1'b0;
    end

    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
            S_wr_trig_restart_dly <= 1'b0;
        else
            S_wr_trig_restart_dly <= I_trig_restart[0];
    end
    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
            S_wr_once_finish <= 1'b0;
        else if(I_trig_restart[0] & ~S_wr_trig_restart_dly) 
            S_wr_once_finish <= 1'b0;
        else if(S_current_state == BEND) 
            S_wr_once_finish <= 1'b1;  
        else
            S_wr_once_finish <= S_wr_once_finish;
    end


    assign          S_write_data_ready   = (I_adc_unread_count    >= 11'd40     );
    assign          S_read_data_ready    = (I_dac_unwrite_count   <= 11'd1800   );
    assign          S_write_burst_finish = (S_write_burst_counter == I_burst_len);
    assign          S_read_burst_finish  = (S_read_burst_counter  == I_burst_len);
    assign          S_burst_all_finish   = (S_burst_all_counter   >= I_wr_len   ); 

    always @(posedge I_sys_clk  or negedge I_reset_n)
    begin
        if(~I_reset_n)
        begin
            S_current_state    <= IDLE;
            S_current_state_d1 <= IDLE;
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
        IDLE :
        begin
            if(I_trig_restart[0] & S_write_data_ready & ~S_wr_once_finish)
                S_next_state <= WADDRESS;
            else if(I_trig_restart[1] & S_read_data_ready)
                S_next_state <= RADDRESS;
            else
                S_next_state <= S_current_state;
        end
        WADDRESS :
        begin
            if(S_axi_awvalid & S_axi_awready)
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
            if(S_write_burst_finish & S_axi_wvalid & S_axi_wready)
                S_next_state <= BRESP ;
            else
                S_next_state <= S_current_state;
        end
        BRESP :
        begin
            if(S_axi_bvalid & S_axi_bready)
                if(S_burst_all_finish)
                    S_next_state <= BEND ;
                else if(S_write_data_ready)
                    S_next_state <= WADDRESS ;
                else
                    S_next_state <= S_current_state ;
            else if(S_write_data_ready & S_bresp_alreay_flag)
                S_next_state <= WADDRESS ;
            else
                S_next_state <= S_current_state;
        end
        RDATA :
        begin
            //if(S_read_burst_finish & S_axi_rvalid & S_axi_rready & S_axi_rlast)
            if(S_read_burst_finish & S_axi_rvalid & S_axi_rready)
                S_next_state <= REND ;
            else
                S_next_state <= S_current_state;
        end
        REND :
        begin
            if(S_burst_all_finish)
                S_next_state <= BEND ;
            else if(S_read_data_ready)
                S_next_state <= RADDRESS ;
            else
                S_next_state <= S_current_state;
        end
        BEND :
        begin
            S_next_state <= IDLE;
        end
        default  :
        begin
            if(I_trig_restart[0] & S_write_data_ready & ~S_wr_once_finish)
                S_next_state <= WADDRESS;
            if(I_trig_restart[1] & S_read_data_ready)
                S_next_state <= RADDRESS;
            else
                S_next_state <= S_current_state;
        end
        endcase
    end
    //===============================状态机控制=========================================================================
    //===============================状态机控制=========================================================================
    //===============================状态机控制=========================================================================
    //Write Address Process
    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
        begin
            S_axi_awvalid   <= 1'b0 ;
            S_axi_awaddr    <= 32'b0;
        end
        else if(S_current_state == IDLE)
        begin
            S_axi_awvalid   <= 1'b0;
            S_axi_awaddr    <= I_HP0_Address_Base;
        end
        else if(S_axi_awvalid & S_axi_awready)
        begin
            S_axi_awvalid   <= 1'b0;
            S_axi_awaddr    <= S_axi_awaddr;
        end
        else if((S_current_state == WADDRESS) & ((S_current_state_d1 == BRESP) | (S_current_state_d1 == IDLE)))
        begin
            S_axi_awvalid   <= 1'b1;
            S_axi_awaddr    <= S_axi_awaddr;
        end
        else if((S_current_state == BRESP) & (S_current_state_d1 == WDATA))
        begin
            S_axi_awvalid   <= 1'b0;
            S_axi_awaddr    <= S_axi_awaddr + {21'b0,(I_burst_len+1'b1),3'b0};
        end
        else
        begin
            S_axi_awvalid   <= S_axi_awvalid;
            S_axi_awaddr    <= S_axi_awaddr;
        end
    end

    //Write DATA Process
    assign  O_adc_read_en = (S_current_state == WDATA) & S_axi_wready;
    assign  S_axi_wvalid  = (S_current_state == WDATA);
    assign  S_axi_wdata   = I_adc_data;
    assign  S_axi_wstrb   = 8'hFF;
    assign  S_axi_wlast   = S_write_burst_finish;

    //Get Write Response
    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
            S_axi_bready   <= 1'h0 ;
        else if(S_axi_bready & S_axi_bvalid)
            S_axi_bready   <= 1'h0 ;
        else if(S_current_state == BRESP)
            //S_axi_bready   <= 1'h1 ;
            S_axi_bready   <= S_axi_bvalid ;
        else
            S_axi_bready   <= 1'h0 ;
    end







    //Read Address Process
    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
        begin
            S_axi_arvalid   <= 1'b0 ;
            S_axi_araddr    <= 32'b0;
        end
        else if(S_current_state == IDLE)
        begin
            S_axi_arvalid   <= 1'b0;
            S_axi_araddr    <= I_HP0_Address_Base;
        end
        else if(S_axi_arvalid & S_axi_arready)
        begin
            S_axi_arvalid   <= 1'b0;
            S_axi_araddr    <= S_axi_araddr;
        end
        else if((S_current_state == RADDRESS) & ((S_current_state_d1 == REND) | (S_current_state_d1 == IDLE)))
        begin
            S_axi_arvalid   <= 1'b1;
            S_axi_araddr    <= S_axi_araddr;
        end
        else if((S_current_state == REND) & (S_current_state_d1 == RDATA))
        begin
            S_axi_arvalid   <= 1'b0;
            S_axi_araddr    <= S_axi_araddr + {21'b0,(I_burst_len+1'b1),3'b0};
        end
        else
        begin
            S_axi_arvalid   <= S_axi_arvalid;
            S_axi_araddr    <= S_axi_araddr;
        end
    end

    //Read Address Process
    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
            S_axi_rready   <= 1'h0 ;
        else if(S_current_state == RDATA)
            if(~S_read_burst_finish)
                S_axi_rready <= 1'b1;
            else
                S_axi_rready <= ~S_axi_rvalid;//1'h1 ;
        else
            S_axi_rready   <= 1'h0 ;
    end

    //Get Data_error  Process
    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
            S_get_data_error   <= 1'h0 ;
        else if(S_read_burst_finish & S_axi_rvalid & S_axi_rready)
            S_get_data_error  <= ~S_axi_rlast ;
        else
            S_get_data_error  <= S_get_data_error ;
    end

    //Send Data
    always @(posedge I_sys_clk or negedge I_reset_n)
    begin
        if(~I_reset_n)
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

    assign   O_current_state = S_current_state;
endmodule