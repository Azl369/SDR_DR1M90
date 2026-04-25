/************************************************************\
**	Copyright (c) 2012-2025 Anlogic Inc.
**	All Right Reserved.
\************************************************************/
/************************************************************\
**	Build time: Jan 26 2026 09:43:52
**	TD version	:	6.2.168974
************************************************************/
`timescale 1 ns / 1 ps
module FIFO64
(
  input                         wrst,
  input                         rrst,
  input   [63:0]                di,
  input                         clkw,
  input                         clkr,
  input                         we,
  input                         re,
  output  [63:0]                dout,
  output                        empty_flag,
  output                        full_flag,
  output  [10:0]                fifo_wrpointer,
  output  [10:0]                fifo_rdpointer
);

  fifo_68aca6abbd78
  #(
      .DATA_WIDTH(64),
      .ADDR_WIDTH(11),
      .ASYNC_RESET_RELEASE("SYNC"),
      .CLKMODE("ASYNC"),
      .SSROVERCE("DISABLE"),
      .ECC_ENCODE("DISABLE"),
      .ECC_DECODE("DISABLE")
  )fifo_68aca6abbd78_Inst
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
