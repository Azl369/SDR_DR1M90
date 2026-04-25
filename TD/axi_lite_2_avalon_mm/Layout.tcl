# The Command Lines that defined the layout and widget properties.

set Tab_Tab_0 [add_tab -name {Tab_0} -col_count {1}]

set Spin_Box_C_ADDRESS_MODE [add_param -parent {Tab_0} -name {C_ADDRESS_MODE} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_ADDRESS_MODE -prop {Display Name} -value {C_ADDRESS_MODE}

set Spin_Box_C_HAS_FIXED_WAIT [add_param -parent {Tab_0} -name {C_HAS_FIXED_WAIT} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_HAS_FIXED_WAIT -prop {Display Name} -value {C_HAS_FIXED_WAIT}

set Spin_Box_C_HAS_RESPONSE [add_param -parent {Tab_0} -name {C_HAS_RESPONSE} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_HAS_RESPONSE -prop {Display Name} -value {C_HAS_RESPONSE}

set Spin_Box_C_FIXED_WRITE_WAIT [add_param -parent {Tab_0} -name {C_FIXED_WRITE_WAIT} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_FIXED_WRITE_WAIT -prop {Display Name} -value {C_FIXED_WRITE_WAIT}

set Spin_Box_C_FIXED_READ_WAIT [add_param -parent {Tab_0} -name {C_FIXED_READ_WAIT} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_FIXED_READ_WAIT -prop {Display Name} -value {C_FIXED_READ_WAIT}

set Spin_Box_C_HAS_FIXED_READ_LATENCY [add_param -parent {Tab_0} -name {C_HAS_FIXED_READ_LATENCY} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_HAS_FIXED_READ_LATENCY -prop {Display Name} -value {C_HAS_FIXED_READ_LATENCY}

set Spin_Box_C_READ_LATENCY [add_param -parent {Tab_0} -name {C_READ_LATENCY} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_READ_LATENCY -prop {Display Name} -value {C_READ_LATENCY}

set Spin_Box_C_S_AXI_DATA_WIDTH [add_param -parent {Tab_0} -name {C_S_AXI_DATA_WIDTH} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_S_AXI_DATA_WIDTH -prop {Display Name} -value {C_S_AXI_DATA_WIDTH}

set Spin_Box_C_S_AXI_ID_WIDTH [add_param -parent {Tab_0} -name {C_S_AXI_ID_WIDTH} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_S_AXI_ID_WIDTH -prop {Display Name} -value {C_S_AXI_ID_WIDTH}

set Spin_Box_C_S_AXI_ADDR_WIDTH [add_param -parent {Tab_0} -name {C_S_AXI_ADDR_WIDTH} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_S_AXI_ADDR_WIDTH -prop {Display Name} -value {C_S_AXI_ADDR_WIDTH}

set Spin_Box_C_USE_WSTRB [add_param -parent {Tab_0} -name {C_USE_WSTRB} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_USE_WSTRB -prop {Display Name} -value {C_USE_WSTRB}

set Spin_Box_C_AVM_BURST_WIDTH [add_param -parent {Tab_0} -name {C_AVM_BURST_WIDTH} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_AVM_BURST_WIDTH -prop {Display Name} -value {C_AVM_BURST_WIDTH}

set Spin_Box_C_AXI_LOCK_WIDTH [add_param -parent {Tab_0} -name {C_AXI_LOCK_WIDTH} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_AXI_LOCK_WIDTH -prop {Display Name} -value {C_AXI_LOCK_WIDTH}

set Spin_Box_C_BURST_LENGTH [add_param -parent {Tab_0} -name {C_BURST_LENGTH} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_BURST_LENGTH -prop {Display Name} -value {C_BURST_LENGTH}

set Spin_Box_C_DPHASE_TIMEOUT [add_param -parent {Tab_0} -name {C_DPHASE_TIMEOUT} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_DPHASE_TIMEOUT -prop {Display Name} -value {C_DPHASE_TIMEOUT}

set Spin_Box_C_NUM_ADDRESS_RANGES [add_param -parent {Tab_0} -name {C_NUM_ADDRESS_RANGES} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_NUM_ADDRESS_RANGES -prop {Display Name} -value {C_NUM_ADDRESS_RANGES}

set Spin_Box_C_NUM_OUTSTANDING [add_param -parent {Tab_0} -name {C_NUM_OUTSTANDING} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_NUM_OUTSTANDING -prop {Display Name} -value {C_NUM_OUTSTANDING}

set Spin_Box_C_PROTOCOL [add_param -parent {Tab_0} -name {C_PROTOCOL} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_PROTOCOL -prop {Display Name} -value {C_PROTOCOL}

set Spin_Box_C_BASE1_ADDR [add_param -parent {Tab_0} -name {C_BASE1_ADDR} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_BASE1_ADDR -prop {Display Name} -value {C_BASE1_ADDR}

set Spin_Box_C_BASE2_ADDR [add_param -parent {Tab_0} -name {C_BASE2_ADDR} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_BASE2_ADDR -prop {Display Name} -value {C_BASE2_ADDR}

set Spin_Box_C_BASE3_ADDR [add_param -parent {Tab_0} -name {C_BASE3_ADDR} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_BASE3_ADDR -prop {Display Name} -value {C_BASE3_ADDR}

set Spin_Box_C_BASE4_ADDR [add_param -parent {Tab_0} -name {C_BASE4_ADDR} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_BASE4_ADDR -prop {Display Name} -value {C_BASE4_ADDR}

set Spin_Box_C_HIGH1_ADDR [add_param -parent {Tab_0} -name {C_HIGH1_ADDR} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_HIGH1_ADDR -prop {Display Name} -value {C_HIGH1_ADDR}

set Spin_Box_C_HIGH2_ADDR [add_param -parent {Tab_0} -name {C_HIGH2_ADDR} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_HIGH2_ADDR -prop {Display Name} -value {C_HIGH2_ADDR}

set Spin_Box_C_HIGH3_ADDR [add_param -parent {Tab_0} -name {C_HIGH3_ADDR} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_HIGH3_ADDR -prop {Display Name} -value {C_HIGH3_ADDR}

set Spin_Box_C_HIGH4_ADDR [add_param -parent {Tab_0} -name {C_HIGH4_ADDR} -widget {Spin Box}]
set_widget_prop -widget_id $Spin_Box_C_HIGH4_ADDR -prop {Display Name} -value {C_HIGH4_ADDR}

set Line_Edit_C_FAMILY [add_param -parent {Tab_0} -name {C_FAMILY} -widget {Line Edit}]
set_widget_prop -widget_id $Line_Edit_C_FAMILY -prop {Display Name} -value {C_FAMILY}