source "D:/TD_6.3.0_04/cw/atpl/templa.tcl"
set fd [open "D:/TD_6.3.0_04/cw/atpl/cwc_ip.atpl" r]
set tmpl [read $fd]
close $fd
set parser [::tmpl_parser::tmpl_parser $tmpl]

set ComponentName        {ChipWatcher_0_ChipWatcher}
set bus_num              {5}
set depth                {2048}
set ram_len              {28}
set input_pipe_num       {0}
set output_pipe_num      {0}
set capture_ctrl_exist   {0}
set trig_in_exist        {0}
set trig_out_exist       {0}
set trig_bit_exist       {0}
set trig_bus_num         {5}
set trig_bus_din_num     {28}
set trig_bus_ctrl_len    {72}
set trig_ctrl_len        {128}
set trig_bus_width       {1,1,2,12,12}
set trig_bus_din_pos     {0,1,2,4,16}
set trig_bus_ctrl_pos    {0,4,8,16,44}
set bus_size             { 12 12 2 1 1}
set data_enable          {probe0 probe1 probe2 probe3 probe4 }
set trig_enable          {probe0 probe1 probe2 probe3 probe4 }
set comparator_num       {1 1 1 1 1 }
set fp [open "cw/ChipWatcher_0_ChipWatcher/ChipWatcher_0_ChipWatcher_watcherInst.sv" w+]
puts $fp [eval $parser]
close $fp
