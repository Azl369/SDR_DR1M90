// synthesis syn_black_box 
module ChipWatcher_1_ChipWatcher ( 
    input [0:0] probe0, 
    input [11:0] probe1, 
    input [0:0] probe2, 
    input [11:0] probe3, 
    input [11:0] probe4, 
    input [0:0] probe5, 
    input [11:0] probe6, 
    input [11:0] probe7, 
    input [0:0] probe8, 
    input [3:0] probe9, 
    input [0:0] probe10,   
    input       clk  
);
    localparam string IP_TYPE  = "ChipWatcher";
    localparam CWC_BUS_NUM     = 11;
    localparam INPUT_PIPE_NUM  = 0;
    localparam OUTPUT_PIPE_NUM = 0;
    localparam RAM_DATA_DEPTH  = 1024; 
     
    localparam integer CWC_BUS_WIDTH   [CWC_BUS_NUM-1:0] = {1,12,1,12,12,1,12,12,1,4,1};
    localparam integer CWC_DATA_ENABLE [CWC_BUS_NUM-1:0] = {1,1,1,1,1,1,1,1,1,1,1};    
    localparam integer CWC_TRIG_ENABLE [CWC_BUS_NUM-1:0] = {1,1,1,1,1,1,1,1,1,1,1};    
    localparam integer CWC_COMPARATOR_NUM [CWC_BUS_NUM-1:0] = {1,1,1,1,1,1,1,1,1,1,1};
    
endmodule



