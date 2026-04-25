import_device dr1_90.db -package DR1M90GEG484
set_param flow ooc_flow on
read_verilog -file "ChipWatcher_b2aa2baeab6a_watcherInst.sv"
optimize_rtl
map_macro
map
pack
report_area -file ChipWatcher_b2aa2baeab6a_gate.area
export_db -mode ooc "ChipWatcher_b2aa2baeab6a_ooc.db"
