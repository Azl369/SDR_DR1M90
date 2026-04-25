source "D:/anlogic/TD6.3/cw/atpl/templa.tcl"
set fd [open "D:/anlogic/TD6.3/cw/atpl/cwc_ip.atpl" r]
set tmpl [read $fd]
close $fd
set parser [::tmpl_parser::tmpl_parser $tmpl]

set ComponentName        {ADC_RXFIFO_50_CWC_ChipWatcher}
set bus_num              {3}
set depth                {4096}
set ram_len              {59}
set input_pipe_num       {0}
set output_pipe_num      {0}
set capture_ctrl_exist   {0}
set trig_in_exist        {0}
set trig_out_exist       {0}
set trig_bit_exist       {0}
set trig_bus_num         {3}
set trig_bus_din_num     {59}
set trig_bus_ctrl_len    {128}
set trig_ctrl_len        {184}
set trig_bus_width       {8,1,50}
set trig_bus_din_pos     {0,8,9}
set trig_bus_ctrl_pos    {0,20,24}
set bus_size             { 50 1 8}
set data_enable          {probe0 probe1 probe2 }
set trig_enable          {probe0 probe1 probe2 }
set comparator_num       {1 1 1 }
set fp [open "cw/ADC_RXFIFO_50_CWC_ChipWatcher/ADC_RXFIFO_50_CWC_ChipWatcher_watcherInst.sv" w+]
puts $fp [eval $parser]
close $fp
