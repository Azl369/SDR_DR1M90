# =============================================================================
# run_stub.tcl — ModelSim simulation using behavioral IDDR stub
# =============================================================================
# Fallback: if the encrypted Anlogic library fails to compile, use this instead.
# Usage:  do run_stub.tcl
# =============================================================================

quit -sim

# All files are local

if {[file exists work]} {
    vdel -all -lib work
}
vlib work
vmap work work

# Compile behavioral IDDR stub instead of encrypted library
vlog -work work +define+ANLOGIC_DR1 "./dr1_logic_iddr_stub.v"

vlog -work work +define+ANLOGIC_DR1 "./lvds_rx_unpack_mode9.v"

vlog -work work -sv +define+ANLOGIC_DR1 "./tb_lvds_rx_unpack_mode9.sv"

vsim -t 1ps -voptargs="+acc" work.tb_lvds_rx_unpack_mode9

add wave -divider "Clock & Reset"
add wave /tb_lvds_rx_unpack_mode9/data_clk
add wave /tb_lvds_rx_unpack_mode9/reset_n

add wave -divider "DDR Input"
add wave -radix decimal /tb_lvds_rx_unpack_mode9/ddr_data
add wave /tb_lvds_rx_unpack_mode9/ddr_frame

add wave -divider "Frame Decode"
add wave -radix binary /tb_lvds_rx_unpack_mode9/frame_hist
add wave /tb_lvds_rx_unpack_mode9/frame_locked

add wave -divider "RX1 Output"
add wave -radix decimal /tb_lvds_rx_unpack_mode9/rx1_i
add wave -radix decimal /tb_lvds_rx_unpack_mode9/rx1_q
add wave /tb_lvds_rx_unpack_mode9/rx1_valid

add wave -divider "RX2 Output"
add wave -radix decimal /tb_lvds_rx_unpack_mode9/rx2_i
add wave -radix decimal /tb_lvds_rx_unpack_mode9/rx2_q
add wave /tb_lvds_rx_unpack_mode9/rx2_valid

run 10us
wave zoom full

puts "Simulation complete (stub mode)."
