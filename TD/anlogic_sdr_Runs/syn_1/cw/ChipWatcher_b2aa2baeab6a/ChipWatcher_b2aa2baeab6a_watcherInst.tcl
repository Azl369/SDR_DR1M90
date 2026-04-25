source "D:/Anlogic/cw/atpl/templa.tcl"
set fd [open "D:/Anlogic/cw/atpl/cwc_ip.atpl" r]
set tmpl [read $fd]
close $fd
set parser [::tmpl_parser::tmpl_parser $tmpl]

set ComponentName        ChipWatcher_b2aa2baeab6a
set bus_num              5
set depth                2048
set ram_len              50
set input_pipe_num       0
set output_pipe_num      0
set capture_ctrl_exist   0
set trig_bus_num         5
set trig_bus_din_num     50
set trig_bus_ctrl_len    170
set trig_ctrl_len        190
set trig_bus_width       { 12,12,2,12,12 };
set trig_bus_din_pos     { 0,12,24,26,38 };
set trig_bus_ctrl_pos    { 0,40,80,90,130 };
set bus_size             {  12 12 2 12 12 }
set data_enable          { probe0 probe1 probe2 probe3 probe4 }
set trig_enable          { probe0 probe1 probe2 probe3 probe4 }
set fp [open "cw/ChipWatcher_b2aa2baeab6a/ChipWatcher_b2aa2baeab6a_watcherInst.sv" w+]
puts $fp [eval $parser]
close $fp
