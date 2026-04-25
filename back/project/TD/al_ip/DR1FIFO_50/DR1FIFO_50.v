/************************************************************\
**	Copyright (c) 2012-2025 Anlogic Inc.
**	All Right Reserved.
\************************************************************/
/************************************************************\
**	Build time: Jan 24 2026 15:41:55
**	TD version	:	6.2.168974
************************************************************/
`timescale 1 ns / 1 ps
module DR1FIFO_50
(
  input                         wrst,
  input                         rrst,
  input   [49:0]                di,
  input                         clkw,
  input                         clkr,
  input                         we,
  input                         re,
  output  [49:0]                dout,
  output                        empty_flag,
  output                        full_flag,
  output  [8:0]                 fifo_wrpointer,
  output  [8:0]                 fifo_rdpointer
);

  fifo_ddfbd3b28dad
  #(
      .DATA_WIDTH(50),
      .ADDR_WIDTH(9),
      .ASYNC_RESET_RELEASE("SYNC"),
      .CLKMODE("ASYNC"),
      .SSROVERCE("DISABLE"),
      .ECC_ENCODE("DISABLE"),
      .ECC_DECODE("DISABLE")
  )fifo_ddfbd3b28dad_Inst
  (
      .wrst(wrst),
      .rrst(rrst),
      .di(di),
      .clkw(clkw),
      .clkr(clkr),
      .we(we),
      .re(re),
      .dout(dout),
      .empty_flag(empty_flag),
      .full_flag(full_flag),
      .fifo_wrpointer(fifo_wrpointer),
      .fifo_rdpointer(fifo_rdpointer)
  );
endmodule
