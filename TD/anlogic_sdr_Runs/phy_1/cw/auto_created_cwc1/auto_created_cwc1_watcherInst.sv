module auto_created_cwc1 (  
    cwc_rst, cwc_control, cwc_status, cwc_trig_clk, cwc_bus_din, ram_data_din
);

    localparam CWC_BUS_NUM = 18;
    localparam CWC_BUS_DIN_NUM = 263;
    localparam CWC_CTRL_LEN = 638;
    localparam CWC_BUS_CTRL_LEN = 582;
    localparam RAM_LEN = 263;
    localparam INPUT_PIPE_NUM = 0;
    localparam OUTPUT_PIPE_NUM = 0;
    localparam RAM_DATA_DEPTH = 1024;
    localparam CWC_CAPTURE_CTRL_EXIST = 0;
    localparam BIT_EDGE_TRIG_EXIST = 0;
    localparam integer CWC_BUS_WIDTH[0:17] = {8,2,1,1,1,2,64,11,32,8,32,64,32,1,1,1,1,1};
    localparam integer CWC_BUS_DIN_POS[0:17] = {0,8,10,11,12,13,15,79,90,122,130,162,226,258,259,260,261,262};    
    localparam integer CWC_BUS_CTRL_POS[0:17] = {0,20,28,32,36,40,48,180,206,274,294,362,494,562,566,570,574,578};    

    input                                            cwc_rst;       
    input  [CWC_CTRL_LEN-1:0]                        cwc_control;   
    output [23:0]                                    cwc_status;    //cwc status register 
    input                                            cwc_trig_clk;  //cwc trigger clock
    input  [CWC_BUS_DIN_NUM-1:0]                     cwc_bus_din;   //cwc trigger bus input
    input  [RAM_LEN-1:0]                             ram_data_din;

    top_cwc_hub #(
        .CWC_BUS_NUM(CWC_BUS_NUM),
        .CWC_BUS_DIN_NUM(CWC_BUS_DIN_NUM),
        .CWC_CTRL_LEN(CWC_CTRL_LEN),
        .CWC_BUS_CTRL_LEN(CWC_BUS_CTRL_LEN),
        .CWC_BUS_WIDTH(CWC_BUS_WIDTH),
        .CWC_BUS_DIN_POS(CWC_BUS_DIN_POS),
        .CWC_BUS_CTRL_POS(CWC_BUS_CTRL_POS),
        .RAM_DATA_DEPTH(RAM_DATA_DEPTH),
        .CWC_CAPTURE_CTRL_EXIST(CWC_CAPTURE_CTRL_EXIST),
        .BIT_EDGE_TRIG_EXIST(BIT_EDGE_TRIG_EXIST),
        .RAM_LEN(RAM_LEN),
        .INPUT_PIPE_NUM(INPUT_PIPE_NUM),
        .OUTPUT_PIPE_NUM(OUTPUT_PIPE_NUM)
    ) wrapper_cwc_top(
        .cwc_trig_clk(cwc_trig_clk),
        .cwc_control(cwc_control),
        .cwc_status(cwc_status),
        .cwc_rst(cwc_rst),
        .cwc_bus_din(cwc_bus_din),
        .ram_data_din(ram_data_din)
    );
endmodule


