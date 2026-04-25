# The Command Lines that defined the parameter attributes.

set_param -param_id {C_ADDRESS_MODE} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_HAS_FIXED_WAIT} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_HAS_RESPONSE} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_FIXED_WRITE_WAIT} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_FIXED_READ_WAIT} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_HAS_FIXED_READ_LATENCY} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_READ_LATENCY} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_S_AXI_DATA_WIDTH} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_S_AXI_ID_WIDTH} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_S_AXI_ADDR_WIDTH} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_USE_WSTRB} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_AVM_BURST_WIDTH} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_AXI_LOCK_WIDTH} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_BURST_LENGTH} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_DPHASE_TIMEOUT} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_NUM_ADDRESS_RANGES} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_NUM_OUTSTANDING} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_PROTOCOL} -data_type {Integer} -min {-2147483648} -max {2147483647}
set_param -param_id {C_BASE1_ADDR} -data_type {Integer}
set_param -param_id {C_BASE2_ADDR} -data_type {Integer}
set_param -param_id {C_BASE3_ADDR} -data_type {Integer}
set_param -param_id {C_BASE4_ADDR} -data_type {Integer}
set_param -param_id {C_HIGH1_ADDR} -data_type {Integer}
set_param -param_id {C_HIGH2_ADDR} -data_type {Integer}
set_param -param_id {C_HIGH3_ADDR} -data_type {Integer}
set_param -param_id {C_HIGH4_ADDR} -data_type {Integer}
set_param -param_id {C_FAMILY} -data_type {String}
# The Tcl Procs that used in parameter dependency.

proc updateRelValue { value } {
 set tmp $value
 return $tmp
}