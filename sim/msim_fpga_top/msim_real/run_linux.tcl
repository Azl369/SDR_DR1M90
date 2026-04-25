# =============================================================================
# ModelSim Run Script — FPGA_TOP with Real Anlogic Primitives & IPs (Linux)
# =============================================================================
# Usage:  cd ~/sim_fpga_top
#         /exportEDA/mentor/modelsim-2020.4/modeltech/linux_x86_64/vsim -c -do run.tcl
# =============================================================================

quit -sim

if {[file exists work]} { vdel -lib work -all }
vlib work

set DEFINES "+define+CMOS_LVDS=2+ANLOGIC_DR1"

# --- 1. Anlogic DR1 Primitives ---
puts "=== Compiling Anlogic Primitives ==="
vlog -work work $DEFINES \
    dr1_prim/dr1_phy_gsr.v         \
    dr1_prim/dr1_logic_bufg.v      \
    dr1_prim/dr1_logic_iobuf.v     \
    dr1_prim/dr1_logic_io.v        \
    dr1_prim/dr1_phy_gclk.v        \
    dr1_prim/dr1_phy_pll.v         \
    dr1_prim/dr1_logic_fifo.v      \
    dr1_prim/dr1_logic_ramfifo.v   \
    dr1_prim/dr1_logic_eram.v      \
    dr1_prim/dr1_logic_dram.v      \
    dr1_prim/dr1_logic_slice.v     \
    dr1_prim/dr1_logic_seq_div.v   \
    dr1_prim/dr1_phy_pad.v

# --- 2. Anlogic IP: PLL ---
puts "=== Compiling PLL IP ==="
vlog -work work $DEFINES \
    +incdir+ip_pll/include \
    ip_pll/dr1_phy_pll_5fae269c6054.v \
    ip_pll/PLLF9F0D0P0_0.v

# --- 3. Anlogic IP: DR1_SOFT_FIFO50 ---
puts "=== Compiling FIFO50 IP ==="
vlog -work work $DEFINES \
    +incdir+ip_fifo50/include \
    ip_fifo50/soft_fifo_core_c9319bef8023.v \
    ip_fifo50/soft_fifo_c9319bef8023.v \
    ip_fifo50/DR1_SOFT_FIFO50.v

# --- 4. Anlogic IP: Soft_FIFO_64 ---
puts "=== Compiling FIFO64 IP ==="
vlog -work work $DEFINES \
    +incdir+ip_fifo64/include \
    ip_fifo64/soft_fifo_core_d24ddfe74d7a.v \
    ip_fifo64/soft_fifo_d24ddfe74d7a.v \
    ip_fifo64/Soft_FIFO_64.v

# --- 5. Anlogic IP: RX_ERAM ---
puts "=== Compiling RX_ERAM IP ==="
vlog -work work $DEFINES \
    +incdir+ip_rxeram/include \
    ip_rxeram/ram_15d6d20984a1.v \
    ip_rxeram/RX_ERAM.v

# --- 6. Anlogic IP: ChipWatchers ---
puts "=== Compiling ChipWatcher IPs ==="
vlog -work work -sv $DEFINES \
    +incdir+ip_cw0/include \
    ip_cw0/ChipWatcher_0_ChipWatcher.sv \
    ip_cw0/ChipWatcher_0.v

vlog -work work -sv $DEFINES \
    +incdir+ip_cw1/include \
    ip_cw1/ChipWatcher_1_ChipWatcher.sv \
    ip_cw1/ChipWatcher_1.v

vlog -work work -sv $DEFINES \
    +incdir+ip_iqw/include \
    ip_iqw/IQwatcher_ChipWatcher.sv \
    ip_iqw/IQwatcher.v

# --- 7. RTL Design ---
# -suppress 2730: implicit net (commented-out _N diff ports still referenced
#                 inside generate branches for non-DR1 paths)
# -suppress 2388: re-declaration in same scope (FPGA_Reg forward refs)
puts "=== Compiling RTL Design ==="
vlog -work work $DEFINES -suppress 2730 -suppress 2388 \
    rtl/cdc_level_sync.v       \
    rtl/cdc_pulse_toggle.v     \
    rtl/prbs_generator_IQ.v    \
    rtl/prbs_seq_checker_IQ.v  \
    rtl/Burst_Control1.v       \
    rtl/ERAME_Interface.v      \
    rtl/FPGA_Reg.v             \
    rtl/DAC_Interface.v        \
    rtl/ADC_Interface.v        \
    rtl/lvds_rx_unpack_mode9.v \
    rtl/FPGA_TOP.v

# --- 8. Testbench ---
puts "=== Compiling Testbench ==="
vlog -work work -sv $DEFINES \
    tb_fpga_top_lvds.sv

# --- 9. Load & Run ---
puts "=== Loading Simulation ==="
vsim -t 1ps -voptargs="+acc" \
    work.tb_fpga_top_lvds \
    work.DR1_PHY_GSR

puts "=== Running ==="
log -r /*
run -all
puts "=== Simulation done. WLF saved to vsim.wlf ==="
puts "=== To view waves: vsim -view vsim.wlf -do wave_rx.do ==="
quit -f
