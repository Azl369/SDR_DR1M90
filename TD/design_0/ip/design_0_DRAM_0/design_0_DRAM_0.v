/************************************************************\
**	Copyright (c) 2012-2025 Anlogic Inc.
**	All Right Reserved.
\************************************************************/
/************************************************************\
**	Build time: Mar 10 2026 18:25:28
**	TD version	:	6.2.178840
************************************************************/
`timescale 1 ns / 1 ps
module design_0_DRAM_0
(
  input   [7:0]                 di,
  input   [2:0]                 waddr,
  input   [2:0]                 raddr,
  input                         wclk,
  input                         we,
  output  [7:0]                 rdo
);

  dram_7691227255ec
  #(
      .DATA_WIDTH_W(8),
      .ADDR_WIDTH_W(3),
      .DATA_DEPTH_W(8),
      .DATA_WIDTH_R(8),
      .ADDR_WIDTH_R(3),
      .DATA_DEPTH_R(8),
      .INIT_FILE("NONE"),
      .FILL_ALL("NONE")
  )dram_7691227255ec_Inst
  (
      .di(di),
      .waddr(waddr),
      .raddr(raddr),
      .wclk(wclk),
      .we(we),
      .rdo(rdo)
  );
endmodule
