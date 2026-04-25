
`timescale 1 ns / 1 ps

module dram_7691227255ec (
 
	di, waddr, we, wclk, rdo, raddr

);
	parameter DATA_WIDTH_W = 5; 
	parameter ADDR_WIDTH_W = 3;
	parameter DATA_DEPTH_W = 5;
	parameter DATA_WIDTH_R = 5;
	parameter ADDR_WIDTH_R = 3;
	parameter DATA_DEPTH_R = 5;
	parameter INIT_FILE    ="NONE";
	parameter FILL_ALL     ="NONE";

	input  [DATA_WIDTH_W-1:0] di;
	input  [ADDR_WIDTH_W-1:0] waddr;
	input  [ADDR_WIDTH_R-1:0] raddr;
	input  wclk;
	input  we;
	 
	output [DATA_WIDTH_R-1:0] rdo;
	
	DR1_LOGIC_DRAM #(
	
 		.INIT_FILE(INIT_FILE),
		.FILL_ALL(FILL_ALL),
		
		.READREG("DISABLE"),
		
		.RESETMODE("SYNC"),
		
		.DATA_WIDTH_W(DATA_WIDTH_W),
		.ADDR_WIDTH_W(ADDR_WIDTH_W),
		.DATA_DEPTH_W(DATA_DEPTH_W),
		.DATA_WIDTH_R(DATA_WIDTH_R),
		.ADDR_WIDTH_R(ADDR_WIDTH_R),
		.DATA_DEPTH_R(DATA_DEPTH_R)
		) username_inst (
		.di(di),
		.waddr(waddr),
		.wclk(wclk),
		.we(we),
		
		.rclk(1'b0),
		.rrst(1'b0),
		.rce(1'b0),
		.rdoq(),
		.rdo(rdo),
		
		.raddr(raddr)
	);

endmodule
