/************************************************************\
**	Copyright (c) 2012-2026 Anlogic Inc.
**	All Right Reserved.
\************************************************************/
/************************************************************\
**	Gen time	:	Apr 21 2026 15:50:11
**	IpTool version	:	2026.03(193825 2026/03/31)
**	App version	:	Release: 6.3.0
**	Ip Version	:	1.1
\************************************************************/
module ChipWatcher_1
(
  input   [0:0]                 probe0,
  input   [11:0]                probe1,
  input   [0:0]                 probe2,
  input   [11:0]                probe3,
  input   [11:0]                probe4,
  input   [0:0]                 probe5,
  input   [11:0]                probe6,
  input   [11:0]                probe7,
  input   [0:0]                 probe8,
  input   [3:0]                 probe9,
  input   [0:0]                 probe10,
  input                         clk
);

  ChipWatcher_1_ChipWatcher  ChipWatcher_Inst
  (
      .probe0(probe0),
      .probe1(probe1),
      .probe2(probe2),
      .probe3(probe3),
      .probe4(probe4),
      .probe5(probe5),
      .probe6(probe6),
      .probe7(probe7),
      .probe8(probe8),
      .probe9(probe9),
      .probe10(probe10),
      .clk(clk)
  );
endmodule
