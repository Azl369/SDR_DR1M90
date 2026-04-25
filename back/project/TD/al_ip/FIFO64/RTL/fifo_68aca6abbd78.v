
`timescale 1 ns / 1 ps

module fifo_68aca6abbd78 (
	dout, 
	empty_flag, 
	full_flag, 
	fifo_wrpointer, 
	fifo_rdpointer, 
	
	wrst, 
	rrst, 
	di, 
	
	clkr, 
	clkw, 
	
	we, 
	re
);
    parameter DATA_WIDTH          = 8;
    parameter ADDR_WIDTH          = 8;
    
    parameter ASYNC_RESET_RELEASE = "ASYNC";
    parameter CLKMODE             = "ASYNC";
    parameter SSROVERCE           = "DISABLE";
    parameter ECC_ENCODE          = "DISABLE";
    parameter ECC_DECODE          = "DISABLE";

	input                         wrst;
    input                         rrst;
    input     [DATA_WIDTH-1:0]    di;
    
    input                         clkw;
    input                         clkr;
    
    input                         we;
    input                         re;
    output    [DATA_WIDTH-1:0]    dout;
    output                        empty_flag;
    output                        full_flag;
    output    [ADDR_WIDTH-1:0]    fifo_wrpointer;
    output    [ADDR_WIDTH-1:0]    fifo_rdpointer;
    
    DR1_LOGIC_FIFO #( 
    
    	.DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        
        .REGMODE_R("OUTREG"),
        
        .FIRSTWRITE_RD("DISABLE"),
        .ASYNC_RESET_RELEASE(ASYNC_RESET_RELEASE),
        .CLKMODE(CLKMODE),
        .SSROVERCE(SSROVERCE),
        .ECC_ENCODE(ECC_ENCODE),
        .ECC_DECODE(ECC_DECODE)
    ) username_inst (
        .wrst(wrst),
        .rrst(rrst),
        .di(di),
        
        .clkw(clkw),
        .clkr(clkr),
        
        .we(we),
        .csw(3'b111),
        .dout(dout),
        .re(re),
        .csr(3'b111),
        .empty_flag(empty_flag),
        
        .full_flag(full_flag),
        
        .ecc_sbiterr(),
        .ecc_dbiterr(),
        
        .fifo_wrpointer(fifo_wrpointer),
        .fifo_rdpointer(fifo_rdpointer)
    );

endmodule
