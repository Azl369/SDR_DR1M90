# =============================================================================
# run.tcl — ModelSim simulation script for lvds_rx_unpack_mode9
# =============================================================================
# Usage: In ModelSim, cd to this directory and run:
#   do run.tcl
# =============================================================================

# Quit any previous simulation
quit -sim

# ---------- Paths ----------
# Anlogic sim library: adjust this path to match your server installation
set ANLOGIC   "D:/TD_6.3.0_04/sim_release/dr1"

# ---------- Create work library ----------
if {[file exists work]} {
    vdel -all -lib work
}
vlib work
vmap work work

# ---------- Compile Anlogic DR1 primitives (encrypted, ModelSim can decrypt) ----------
vlog -work work +define+ANLOGIC_DR1 "./dr1_phy_gsr.v"
vlog -work work +define+ANLOGIC_DR1 "./dr1_logic_io.v"

# ---------- Compile RTL ----------
vlog -work work +define+ANLOGIC_DR1 "./lvds_rx_unpack_mode9.v"

# ---------- Compile Testbench ----------
vlog -work work -sv +define+ANLOGIC_DR1 "./tb_lvds_rx_unpack_mode9.sv"

# ---------- Elaborate & Run ----------
# DR1_PHY_GSR must be a top-level module (IDDR uses cross-module ref DR1_PHY_GSR.gsrn)
vsim -t 1ps -voptargs="+acc" work.tb_lvds_rx_unpack_mode9 work.DR1_PHY_GSR

# Add key signals to wave window
add wave -divider "Clock & Reset"
add wave /tb_lvds_rx_unpack_mode9/data_clk
add wave /tb_lvds_rx_unpack_mode9/reset_n

add wave -divider "DDR Input (pre-IDDR)"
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

add wave -divider "DUT Internal — IDDR"
add wave -radix decimal /tb_lvds_rx_unpack_mode9/DUT/iddr_q0
add wave -radix decimal /tb_lvds_rx_unpack_mode9/DUT/iddr_q1
add wave /tb_lvds_rx_unpack_mode9/DUT/frame_q0
add wave /tb_lvds_rx_unpack_mode9/DUT/frame_q1

add wave -divider "DUT Internal — Pipeline"
add wave -radix decimal /tb_lvds_rx_unpack_mode9/DUT/data_p_dly
add wave -radix decimal /tb_lvds_rx_unpack_mode9/DUT/data_n_dly
add wave -radix binary  /tb_lvds_rx_unpack_mode9/DUT/frame_hist

# Run simulation
run 100us

# Zoom to fit
wave zoom full

puts "============================================"
puts "  Simulation complete. Check wave window."
puts "============================================"
