import_device dr1_90.db -package DR1M90GEG484
set_param flow ooc_flow on
read_verilog -file "auto_created_cwc4_watcherInst.sv"
optimize_rtl
map_macro
map
pack
report_area -file auto_created_cwc4_gate.area
export_db -mode ooc "auto_created_cwc4_ooc.db"
