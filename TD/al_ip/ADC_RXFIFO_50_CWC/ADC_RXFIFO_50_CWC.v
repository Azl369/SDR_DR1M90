/************************************************************\
**	Copyright (c) 2012-2026 Anlogic Inc.
**	All Right Reserved.
\************************************************************/
/************************************************************\
**	Gen time	:	Apr 24 2026 17:43:07
**	IpTool version	:	2026.03(193825 2026/03/31)
**	App version	:	Release: 6.3.0
**	Ip Version	:	1.1
\************************************************************/
module ADC_RXFIFO_50_CWC
(
  input   [49:0]                probe0,
  input   [0:0]                 probe1,
  input   [7:0]                 probe2,
  input                         clk
);

  ADC_RXFIFO_50_CWC_ChipWatcher  ChipWatcher_Inst
  (
      .probe0(probe0),
      .probe1(probe1),
      .probe2(probe2),
      .clk(clk)
  );
endmodule
