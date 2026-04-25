source "D:/anlogic/TD6.3/cw/atpl/templa.tcl"
set fd [open "D:/anlogic/TD6.3/cw/atpl/cwc.atpl" r]
set tmpl [read $fd]
close $fd
set parser [::tmpl_parser::tmpl_parser $tmpl]

set ComponentName        {auto_created_cwc2}
set bus_num              {9}
set cwc_ctrl_len         {176}
set cwc_bus_ctrl_len     {120}
set bus_din_num          {47}
set ram_len              {47}
set input_pipe_num       {0}
set output_pipe_num      {0}
set depth                {1024}
set capture_ctrl_exist   {0}
set trig_in_exist        {0}
set trig_out_exist       {0}
set trig_bit_exist       {0}
set bus_width            {16,16,6,4,1,1,1,1,1}
set bus_din_pos          {0,16,32,38,42,43,44,45,46}
set bus_ctrl_pos         {0,36,72,88,100,104,108,112,116}
set fp [open "cw/auto_created_cwc2/auto_created_cwc2_watcherInst.sv" w+]
puts $fp [eval $parser]
close $fp
