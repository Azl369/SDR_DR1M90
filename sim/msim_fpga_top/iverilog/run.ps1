# =============================================================================
# Icarus Verilog Run Script for FPGA_TOP LVDS RX + ADC_Interface Simulation
# =============================================================================
# Usage:  powershell -File run.ps1
# =============================================================================

$ErrorActionPreference = "Stop"

$STUB_DIR = ".."
$RTL_DIR  = "../../../RTL"

# Output filenames
$VVP_FILE = "fpga_top_lvds.vvp"
$VCD_FILE = "fpga_top_lvds.vcd"

# Clean previous outputs
if (Test-Path $VVP_FILE) { Remove-Item $VVP_FILE }
if (Test-Path $VCD_FILE) { Remove-Item $VCD_FILE }

Write-Host "=== Compiling with iverilog ===" -ForegroundColor Cyan

iverilog -g2012 `
    -DCMOS_LVDS=2 -DANLOGIC_DR1=1 `
    -s tb_fpga_top_lvds -s DR1_PHY_GSR `
    -o $VVP_FILE `
    $STUB_DIR/anlogic_prim_stubs.v `
    $STUB_DIR/anlogic_ip_stubs.v `
    $RTL_DIR/cdc_level_sync.v `
    $RTL_DIR/cdc_pulse_toggle.v `
    $RTL_DIR/prbs_generator_IQ.v `
    $RTL_DIR/prbs_seq_checker_IQ.v `
    $RTL_DIR/Burst_Control1.v `
    $RTL_DIR/ERAME_Interface.v `
    $RTL_DIR/FPGA_Reg.v `
    $RTL_DIR/DAC_Interface.v `
    $RTL_DIR/ADC_Interface.v `
    $RTL_DIR/lvds_rx_unpack_mode9.v `
    $RTL_DIR/FPGA_TOP.v `
    $STUB_DIR/tb_fpga_top_lvds.sv

if ($LASTEXITCODE -ne 0) {
    Write-Host "=== COMPILE FAILED ===" -ForegroundColor Red
    exit 1
}

Write-Host "=== Compile OK, running simulation ===" -ForegroundColor Green

vvp -n $VVP_FILE

if ($LASTEXITCODE -ne 0) {
    Write-Host "=== SIMULATION FAILED ===" -ForegroundColor Red
    exit 1
}

Write-Host "=== Simulation complete ===" -ForegroundColor Green
if (Test-Path $VCD_FILE) {
    $sz = (Get-Item $VCD_FILE).Length / 1MB
    Write-Host ("VCD file: {0} ({1:F1} MB)" -f $VCD_FILE, $sz) -ForegroundColor Yellow
}
