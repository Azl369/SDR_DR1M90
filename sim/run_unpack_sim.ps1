Set-Location $PSScriptRoot

$iverilog = Get-Command iverilog -ErrorAction SilentlyContinue
$vvp = Get-Command vvp -ErrorAction SilentlyContinue

if (-not $iverilog -or -not $vvp) {
    Write-Host "iverilog/vvp not found in PATH."
    Write-Host "Please install Icarus Verilog, or run the same filelist with your simulator."
    exit 1
}

# Use Anlogic DR1 IDDR primitives (real simulation model from TD toolchain)
iverilog -g2012 -o tb_lvds_rx_unpack_mode9.vvp -f filelist_unpack.f
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

vvp tb_lvds_rx_unpack_mode9.vvp
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Simulation done. Waveform: tb_lvds_rx_unpack_mode9.vcd"
