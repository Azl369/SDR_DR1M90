import_device dr1_90.db -package DR1M90GEG484
set_param flow ooc_flow on
read_verilog -dir "C:/Anlogic/TD_6.2.1_Engineer_6.2.168.974/ip/apm/apm_cwc" -global_include "debug_hub_define.v" -top top_debug_hub
optimize_rtl
map_macro
map
pack
report_area -file top_debug_hub_gate.area
export_db -mode ooc "top_debug_hub_ooc.db"
