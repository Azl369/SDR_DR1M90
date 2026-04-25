Set-Location $PSScriptRoot

$iverilog = Get-Command iverilog -ErrorAction SilentlyContinue
$vvp = Get-Command vvp -ErrorAction SilentlyContinue

if (-not $iverilog -or -not $vvp) {
    Write-Host "iverilog/vvp not found in PATH."
    Write-Host "Please install Icarus Verilog, or run the same filelist with your simulator."
    exit 1
}

iverilog -g2012 -o simv -f filelist.f
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

vvp simv
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Simulation done. Waveform: sim_adc_interface_iq.vcd"
