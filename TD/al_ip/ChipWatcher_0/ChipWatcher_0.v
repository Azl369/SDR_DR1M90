/************************************************************\
**	Copyright (c) 2012-2026 Anlogic Inc.
**	All Right Reserved.
\************************************************************/
/************************************************************\
**	Gen time	:	Apr 21 2026 10:12:04
**	IpTool version	:	2026.03(193825 2026/03/31)
**	App version	:	Release: 6.3.0
**	Ip Version	:	1.1
\************************************************************/
module ChipWatcher_0
(
  input   [11:0]                probe0,
  input   [11:0]                probe1,
  input   [1:0]                 probe2,
  input   [0:0]                 probe3,
  input   [0:0]                 probe4,
  input                         clk
);

  ChipWatcher_0_ChipWatcher  ChipWatcher_Inst
  (
      .probe0(probe0),
      .probe1(probe1),
      .probe2(probe2),
      .probe3(probe3),
      .probe4(probe4),
      .clk(clk)
  );
endmodule
