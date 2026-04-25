source "D:/anlogic/TD6.3/cw/atpl/templa.tcl"
set fd [open "D:/anlogic/TD6.3/cw/atpl/cwc.atpl" r]
set tmpl [read $fd]
close $fd
set parser [::tmpl_parser::tmpl_parser $tmpl]

set ComponentName        {auto_created_cwc1}
set bus_num              {18}
set cwc_ctrl_len         {638}
set cwc_bus_ctrl_len     {582}
set bus_din_num          {263}
set ram_len              {263}
set input_pipe_num       {0}
set output_pipe_num      {0}
set depth                {1024}
set capture_ctrl_exist   {0}
set trig_in_exist        {0}
set trig_out_exist       {0}
set trig_bit_exist       {0}
set bus_width            {8,2,1,1,1,2,64,11,32,8,32,64,32,1,1,1,1,1}
set bus_din_pos          {0,8,10,11,12,13,15,79,90,122,130,162,226,258,259,260,261,262}
set bus_ctrl_pos         {0,20,28,32,36,40,48,180,206,274,294,362,494,562,566,570,574,578}
set fp [open "cw/auto_created_cwc1/auto_created_cwc1_watcherInst.sv" w+]
puts $fp [eval $parser]
close $fp
