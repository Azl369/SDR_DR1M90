# This is a default Tcl file for ChipWatcher OOC flow.

import_device dr1_90.db -package DR1M90GEG484

# Enable OOC (Out-of_Context) flow
set_param flow ooc_flow on

# Load synthesis parameters from configuration file
if {[file exists syn_param.cfg]} { 
	source syn_param.cfg
}

# Run synthesis flow
read_verilog -file "ADC_RXFIFO_50_CWC_ChipWatcher_watcherInst.sv"
optimize_rtl
map_macro
map
pack

# Export area and database files
report_area -file ADC_RXFIFO_50_CWC_ChipWatcher_gate.area
export_db -mode ooc ADC_RXFIFO_50_CWC_ChipWatcher_ooc.db

