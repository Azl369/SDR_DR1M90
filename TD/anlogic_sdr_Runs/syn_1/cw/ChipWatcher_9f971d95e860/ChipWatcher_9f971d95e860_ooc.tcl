import_device dr1_90.db -package DR1M90GEG484
set_param flow ooc_flow on
read_verilog -file "ChipWatcher_9f971d95e860_watcherInst.sv"
optimize_rtl
map_macro
map
pack
report_area -file ChipWatcher_9f971d95e860_gate.area
export_db -mode ooc "ChipWatcher_9f971d95e860_ooc.db"
