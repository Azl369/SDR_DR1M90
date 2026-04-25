/************************************************************\
**	Copyright (c) 2012-2025 Anlogic Inc.
**	All Right Reserved.
\************************************************************/
/************************************************************\
**	Build time: Mar 13 2026 14:03:19
**	TD version	:	6.2.178840
************************************************************/
`timescale 1ns/1ps
module TX_ERAM1
(
  output  [31:0]                doa,
  input   [31:0]                dia,
  input   [16:0]                addra,
  input                         wea,
  input                         clka,
  output  [31:0]                dob,
  input   [16:0]                addrb,
  input                         clkb,
  input   [31:0]                dib,
  input                         web
);

  ram_661e4d5a5968
  #(
      .DATA_WIDTH_A(32),
      .ADDR_WIDTH_A(17),
      .DATA_DEPTH_A(131072),
      .DATA_WIDTH_B(32),
      .ADDR_WIDTH_B(17),
      .DATA_DEPTH_B(131072),
      .REGMODE_A("NOREG"),
      .WRITEMODE_A("NORMAL"),
      .RESETMODE_A("ASYNC"),
      .INIT_FILE("NONE"),
      .REGMODE_B("NOREG"),
      .FILL_ALL("NONE"),
      .WRITEMODE_B("READBEFOREWRITE"),
      .RESETMODE_B("ASYNC")
  )ram_661e4d5a5968_Inst
  (
      .doa(doa),
      .dia(dia),
      .addra(addra),
      .wea(wea),
      .clka(clka),
      .dob(dob),
      .addrb(addrb),
      .clkb(clkb),
      .dib(dib),
      .web(web)
  );
endmodule
