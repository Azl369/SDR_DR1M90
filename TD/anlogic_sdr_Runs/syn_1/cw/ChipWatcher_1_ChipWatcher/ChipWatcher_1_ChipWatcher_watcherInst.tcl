source "D:/TD_6.3.0_04/cw/atpl/templa.tcl"
set fd [open "D:/TD_6.3.0_04/cw/atpl/cwc_ip.atpl" r]
set tmpl [read $fd]
close $fd
set parser [::tmpl_parser::tmpl_parser $tmpl]

set ComponentName        {ChipWatcher_1_ChipWatcher}
set bus_num              {11}
set depth                {1024}
set ram_len              {69}
set input_pipe_num       {0}
set output_pipe_num      {0}
set capture_ctrl_exist   {0}
set trig_in_exist        {0}
set trig_out_exist       {0}
set trig_bit_exist       {0}
set trig_bus_num         {11}
set trig_bus_din_num     {69}
set trig_bus_ctrl_len    {172}
set trig_ctrl_len        {228}
set trig_bus_width       {1,4,1,12,12,1,12,12,1,12,1}
set trig_bus_din_pos     {0,1,5,6,18,30,31,43,55,56,68}
set trig_bus_ctrl_pos    {0,4,16,20,48,76,80,108,136,140,168}
set bus_size             { 1 12 1 12 12 1 12 12 1 4 1}
set data_enable          {probe0 probe1 probe2 probe3 probe4 probe5 probe6 probe7 probe8 probe9 probe10 }
set trig_enable          {probe0 probe1 probe2 probe3 probe4 probe5 probe6 probe7 probe8 probe9 probe10 }
set comparator_num       {1 1 1 1 1 1 1 1 1 1 1 }
set fp [open "cw/ChipWatcher_1_ChipWatcher/ChipWatcher_1_ChipWatcher_watcherInst.sv" w+]
puts $fp [eval $parser]
close $fp
