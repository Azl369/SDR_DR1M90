module IQwatcher_ChipWatcher ( 
    input [11:0] probe0, 
    input [11:0] probe1, 
    input [1:0] probe2, 
    input [11:0] probe3, 
    input [11:0] probe4,   
    input       clk  
);  
    localparam CWC_BUS_NUM = 5;
    localparam CWC_BUS_DIN_NUM = 50;
    localparam CWC_CTRL_LEN = 176;
    localparam CWC_BUS_CTRL_LEN = 120;
    localparam INPUT_PIPE_NUM = 0;
    localparam OUTPUT_PIPE_NUM = 0;
    localparam CWC_CAPTURE_CTRL_EXIST = 0;
    localparam RAM_LEN = 50;
    localparam RAM_DATA_DEPTH = 2048;
    localparam STAT_REG_LEN = 24;
    localparam CWC_TRIG_IN_EXIST = 0;
    localparam CWC_TRIG_OUT_EXIST = 0;
    localparam BIT_EDGE_TRIG_EXIST = 0;
    localparam integer CWC_BUS_WIDTH[0:CWC_BUS_NUM-1] = {12,12,2,12,12};
    localparam integer CWC_BUS_DIN_POS[0:CWC_BUS_NUM-1] = {0,12,24,26,38};    
    localparam integer CWC_BUS_CTRL_POS[0:CWC_BUS_NUM-1] = {0,28,56,64,92};

    wire                     cwc_rst;
    wire [CWC_CTRL_LEN-1:0]  cwc_control;
    wire [STAT_REG_LEN-1:0]  cwc_status;  

    top_cwc_hub #(
        .CWC_BUS_NUM(CWC_BUS_NUM),
        .CWC_BUS_DIN_NUM(CWC_BUS_DIN_NUM),
        .CWC_CTRL_LEN(CWC_CTRL_LEN),
        .CWC_BUS_CTRL_LEN(CWC_BUS_CTRL_LEN),
        .CWC_BUS_WIDTH(CWC_BUS_WIDTH),
        .CWC_BUS_DIN_POS(CWC_BUS_DIN_POS),
        .CWC_BUS_CTRL_POS(CWC_BUS_CTRL_POS),
        .CWC_TRIG_IN_EXIST(CWC_TRIG_IN_EXIST),
        .CWC_TRIG_OUT_EXIST(CWC_TRIG_OUT_EXIST),
        .BIT_EDGE_TRIG_EXIST(BIT_EDGE_TRIG_EXIST),
        .RAM_DATA_DEPTH(RAM_DATA_DEPTH),
        .CWC_CAPTURE_CTRL_EXIST(CWC_CAPTURE_CTRL_EXIST),
        .RAM_LEN(RAM_LEN),
        .INPUT_PIPE_NUM(INPUT_PIPE_NUM),
        .OUTPUT_PIPE_NUM(OUTPUT_PIPE_NUM)
    ) wrapper_cwc_top(
        .cwc_trig_clk(clk),
        .cwc_control(cwc_control),
        .cwc_status(cwc_status),
        .cwc_rst(cwc_rst), 
        .cwc_trig_in(1'b0),  
        .cwc_trig_out_ack(1'b0), 
        .cwc_bus_din({probe0,probe1,probe2,probe3,probe4}),
        .ram_data_din({probe0,probe1,probe2,probe3,probe4})
    );

    AL_LOGIC_DEBUGHUB #(
        .CTRL_LEN(CWC_CTRL_LEN),
        .STAT_LEN(STAT_REG_LEN)
    ) wrapper_debughub(
        .clk(clk),
        .control(cwc_control),
        .status(cwc_status),
        .rst(cwc_rst)
    );

endmodule


