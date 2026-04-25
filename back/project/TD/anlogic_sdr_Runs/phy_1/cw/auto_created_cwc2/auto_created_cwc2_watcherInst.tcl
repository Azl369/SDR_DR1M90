source "C:/Anlogic/TD_6.2.1_Engineer_6.2.168.974/cw/atpl/templa.tcl"
set fd [open "C:/Anlogic/TD_6.2.1_Engineer_6.2.168.974/cw/atpl/cwc.atpl" r]
set tmpl [read $fd]
close $fd
set parser [::tmpl_parser::tmpl_parser $tmpl]

set ComponentName        auto_created_cwc2
set bus_num              33
set cwc_ctrl_len         152
set cwc_bus_ctrl_len     132
set bus_din_num          33
set ram_len              33
set input_pipe_num       0
set output_pipe_num      0
set depth                1024
set capture_ctrl_exist   0
set bus_width            { 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1 };
set bus_din_pos          { 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32 };
set bus_ctrl_pos         { 0,4,8,12,16,20,24,28,32,36,40,44,48,52,56,60,64,68,72,76,80,84,88,92,96,100,104,108,112,116,120,124,128 };
set fp [open "cw/auto_created_cwc2/auto_created_cwc2_watcherInst.sv" w+]
puts $fp [eval $parser]
close $fp
