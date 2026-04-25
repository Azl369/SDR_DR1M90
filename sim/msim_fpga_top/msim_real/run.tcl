# =============================================================================
# ModelSim Run Script — FPGA_TOP with Real Anlogic Primitives & IPs
# =============================================================================
# Usage:  cd sim/msim_fpga_top/msim_real
#         vsim -do run.tcl        (GUI)
#         vsim -c -do run.tcl     (batch)
# =============================================================================

# Close any previous simulation
quit -sim

# Create work library
if {[file exists work]} { vdel -lib work -all }
vlib work

# -------------------------------------------------------------------------
# Path definitions
# -------------------------------------------------------------------------
set RTL_DIR    "../../../RTL"
set PRIM_DIR   "D:/TD_6.3.0_04/sim_release/dr1"
set IP_DIR     "../../../TD/al_ip"
set TB_DIR     ".."

# Common defines
set DEFINES "+define+CMOS_LVDS=2+ANLOGIC_DR1"

# -------------------------------------------------------------------------
# 1. Anlogic Primitive Simulation Models (from TD sim_release/dr1)
#    These replace anlogic_prim_stubs.v
# -------------------------------------------------------------------------
puts "=== Compiling Anlogic Primitives ==="
vlog -work work $DEFINES \
    $PRIM_DIR/dr1_phy_gsr.v         \
    $PRIM_DIR/dr1_logic_bufg.v      \
    $PRIM_DIR/dr1_logic_iobuf.v     \
    $PRIM_DIR/dr1_logic_io.v        \
    $PRIM_DIR/dr1_phy_gclk.v        \
    $PRIM_DIR/dr1_phy_pll.v         \
    $PRIM_DIR/dr1_logic_fifo.v      \
    $PRIM_DIR/dr1_logic_ramfifo.v   \
    $PRIM_DIR/dr1_logic_eram.v      \
    $PRIM_DIR/dr1_logic_dram.v      \
    $PRIM_DIR/dr1_logic_slice.v     \
    $PRIM_DIR/dr1_logic_seq_div.v   \
    $PRIM_DIR/dr1_phy_pad.v

# -------------------------------------------------------------------------
# 2. Anlogic IP Cores (from TD/al_ip)
#    These replace anlogic_ip_stubs.v
# -------------------------------------------------------------------------
puts "=== Compiling Anlogic IP: PLL ==="
vlog -work work $DEFINES \
    +incdir+$IP_DIR/PLLF9F0D0P0_0/RTL/include \
    $IP_DIR/PLLF9F0D0P0_0/RTL/dr1_phy_pll_5fae269c6054.v \
    $IP_DIR/PLLF9F0D0P0_0/PLLF9F0D0P0_0.v

puts "=== Compiling Anlogic IP: DR1_SOFT_FIFO50 ==="
vlog -work work $DEFINES \
    +incdir+$IP_DIR/DR1_SOFT_FIFO50/RTL/include \
    $IP_DIR/DR1_SOFT_FIFO50/RTL/soft_fifo_core_c9319bef8023.v \
    $IP_DIR/DR1_SOFT_FIFO50/RTL/soft_fifo_c9319bef8023.v \
    $IP_DIR/DR1_SOFT_FIFO50/DR1_SOFT_FIFO50.v

puts "=== Compiling Anlogic IP: Soft_FIFO_64 ==="
vlog -work work $DEFINES \
    +incdir+$IP_DIR/Soft_FIFO_64/RTL/include \
    $IP_DIR/Soft_FIFO_64/RTL/soft_fifo_core_d24ddfe74d7a.v \
    $IP_DIR/Soft_FIFO_64/RTL/soft_fifo_d24ddfe74d7a.v \
    $IP_DIR/Soft_FIFO_64/Soft_FIFO_64.v

puts "=== Compiling Anlogic IP: ChipWatcher_0 ==="
vlog -work work -sv $DEFINES \
    +incdir+$IP_DIR/ChipWatcher_0/RTL/include \
    $IP_DIR/ChipWatcher_0/RTL/ChipWatcher_0_ChipWatcher.sv \
    $IP_DIR/ChipWatcher_0/ChipWatcher_0.v

puts "=== Compiling Anlogic IP: ChipWatcher_1 ==="
vlog -work work -sv $DEFINES \
    +incdir+$IP_DIR/ChipWatcher_1/RTL/include \
    $IP_DIR/ChipWatcher_1/RTL/ChipWatcher_1_ChipWatcher.sv \
    $IP_DIR/ChipWatcher_1/ChipWatcher_1.v

puts "=== Compiling Anlogic IP: IQwatcher ==="
vlog -work work -sv $DEFINES \
    +incdir+$IP_DIR/IQwatcher/RTL/include \
    $IP_DIR/IQwatcher/RTL/IQwatcher_ChipWatcher.sv \
    $IP_DIR/IQwatcher/IQwatcher.v

# -------------------------------------------------------------------------
# 3. RTL Design Files
# -------------------------------------------------------------------------
puts "=== Compiling RTL Design ==="
vlog -work work $DEFINES \
    $RTL_DIR/cdc_level_sync.v       \
    $RTL_DIR/cdc_pulse_toggle.v     \
    $RTL_DIR/prbs_generator_IQ.v    \
    $RTL_DIR/prbs_seq_checker_IQ.v  \
    $RTL_DIR/Burst_Control1.v       \
    $RTL_DIR/ERAME_Interface.v      \
    $RTL_DIR/FPGA_Reg.v             \
    $RTL_DIR/DAC_Interface.v        \
    $RTL_DIR/ADC_Interface.v        \
    $RTL_DIR/lvds_rx_unpack_mode9.v \
    $RTL_DIR/FPGA_TOP.v

# -------------------------------------------------------------------------
# 4. Testbench
# -------------------------------------------------------------------------
puts "=== Compiling Testbench ==="
vlog -work work -sv $DEFINES \
    $TB_DIR/tb_fpga_top_lvds.sv

# -------------------------------------------------------------------------
# 5. Load Simulation
# -------------------------------------------------------------------------
puts "=== Loading Simulation ==="
vsim -t 1ps -voptargs="+acc" \
    work.tb_fpga_top_lvds \
    work.DR1_PHY_GSR

# -------------------------------------------------------------------------
# 6. Add Waves
# -------------------------------------------------------------------------
# Clock and reset
add wave -divider "Clock & Reset"
add wave -format Logic /tb_fpga_top_lvds/I_DATA_CLK_P
add wave -format Logic /tb_fpga_top_lvds/I_BOARD_CLK
add wave -format Logic /tb_fpga_top_lvds/I_reset_n
add wave -format Logic /tb_fpga_top_lvds/dut/S_RESETB_FP

# LVDS pin-level
add wave -divider "LVDS Pins"
add wave -format Logic /tb_fpga_top_lvds/I_RX_FRAME_P
add wave -format Logic /tb_fpga_top_lvds/tb_drive_en
add wave -radix decimal /tb_fpga_top_lvds/tb_p1_data
add wave -radix decimal /tb_fpga_top_lvds/tb_p0_data

# FPGA_TOP internal: IOTRIBUF output → S_RX_PDATA12
add wave -divider "FPGA_TOP Internal LVDS"
add wave -format Logic /tb_fpga_top_lvds/dut/S_DATA_CLK_D0
add wave -radix hexadecimal /tb_fpga_top_lvds/dut/S_RX_PDATA12
add wave -format Logic /tb_fpga_top_lvds/dut/S_RX_PFRAME
add wave -format Logic /tb_fpga_top_lvds/dut/p0_dir_sel
add wave -format Logic /tb_fpga_top_lvds/dut/p1_dir_sel

# Unpack module outputs
add wave -divider "Unpack Mode9 Output"
add wave -format Logic /tb_fpga_top_lvds/mon_frame_locked
add wave -radix binary  /tb_fpga_top_lvds/mon_frame_hist
add wave -format Logic /tb_fpga_top_lvds/mon_rx1_valid
add wave -radix decimal -format Analog-Step -height 60 /tb_fpga_top_lvds/mon_rx1_i
add wave -radix decimal -format Analog-Step -height 60 /tb_fpga_top_lvds/mon_rx1_q
add wave -format Logic /tb_fpga_top_lvds/mon_rx2_valid
add wave -radix decimal -format Analog-Step -height 60 /tb_fpga_top_lvds/mon_rx2_i
add wave -radix decimal -format Analog-Step -height 60 /tb_fpga_top_lvds/mon_rx2_q

# Counters
add wave -divider "Counters"
add wave -radix unsigned /tb_fpga_top_lvds/rx1_valid_cnt
add wave -radix unsigned /tb_fpga_top_lvds/rx2_valid_cnt
add wave -radix unsigned /tb_fpga_top_lvds/adc_valid_cnt

# ADC_Interface outputs
add wave -divider "ADC_Interface Output"
add wave -format Logic /tb_fpga_top_lvds/mon_adc_data_en
add wave -radix decimal -format Analog-Step -height 60 /tb_fpga_top_lvds/mon_adc_data_i
add wave -radix decimal -format Analog-Step -height 60 /tb_fpga_top_lvds/mon_adc_data_q
add wave -format Logic /tb_fpga_top_lvds/mon_ch_data_en
add wave -radix decimal -format Analog-Step -height 60 /tb_fpga_top_lvds/mon_ch0_out_i
add wave -radix decimal -format Analog-Step -height 60 /tb_fpga_top_lvds/mon_ch0_out_q
add wave -radix decimal -format Analog-Step -height 60 /tb_fpga_top_lvds/mon_ch1_out_i
add wave -radix decimal -format Analog-Step -height 60 /tb_fpga_top_lvds/mon_ch1_out_q

# -------------------------------------------------------------------------
# 7. Run
# -------------------------------------------------------------------------
puts "=== Running Simulation ==="
run -all
