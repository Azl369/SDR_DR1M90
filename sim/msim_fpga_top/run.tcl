# =============================================================================
# ModelSim Run Script for FPGA_TOP LVDS RX Path Simulation
# =============================================================================
# Usage:  vsim -do run.tcl
# =============================================================================

# Close any previous simulation
quit -sim

# Create work library
if {[file exists work]} { vdel -lib work -all }
vlib work

# RTL source directory (relative from sim/msim_fpga_top/)
set RTL_DIR "../../RTL"

# === Compile Anlogic primitive stubs ===
vlog -work work +define+CMOS_LVDS=2 +define+ANLOGIC_DR1 \
    anlogic_prim_stubs.v

# === Compile Anlogic IP stubs ===
vlog -work work +define+CMOS_LVDS=2 +define+ANLOGIC_DR1 \
    anlogic_ip_stubs.v

# === Compile RTL design files ===
vlog -work work +define+CMOS_LVDS=2 +define+ANLOGIC_DR1 \
    $RTL_DIR/cdc_level_sync.v \
    $RTL_DIR/cdc_pulse_toggle.v \
    $RTL_DIR/prbs_generator_IQ.v \
    $RTL_DIR/prbs_seq_checker_IQ.v \
    $RTL_DIR/Burst_Control1.v \
    $RTL_DIR/ERAME_Interface.v \
    $RTL_DIR/FPGA_Reg.v \
    $RTL_DIR/DAC_Interface.v \
    $RTL_DIR/ADC_Interface.v \
    $RTL_DIR/lvds_rx_unpack_mode9.v \
    $RTL_DIR/FPGA_TOP.v

# === Compile Testbench ===
vlog -work work -sv +define+CMOS_LVDS=2 +define+ANLOGIC_DR1 \
    tb_fpga_top_lvds.sv

# === Load simulation ===
# DR1_PHY_GSR must also be loaded as top-level (cross-module reference)
vsim -t 1ps -voptargs="+acc" \
    work.tb_fpga_top_lvds \
    work.DR1_PHY_GSR

# === Add waves ===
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

# === Run ===
run -all
