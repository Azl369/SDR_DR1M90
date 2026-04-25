onerror {resume}
dataset open vsim.wlf wlf0

set fp [open "dump_ch0ch1.csv" w]
puts $fp "time,ch0_i,ch0_q,ch1_i,ch1_q,ch_en"

# Sample at 2x DATA_CLK period (32552ps ≈ 30.72 MSPS per channel)
# From 1.8us to 62us — covers the full active region
for {set t 1800000} {$t < 62000000} {incr t 32552} {
    set c0i [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_ch0_out_i]
    set c0q [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_ch0_out_q]
    set c1i [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_ch1_out_i]
    set c1q [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_ch1_out_q]
    set ce  [examine -time $t -decimal wlf0:/tb_fpga_top_lvds/dut/S_ch_data_en]
    puts $fp "$t,$c0i,$c0q,$c1i,$c1q,$ce"
}
close $fp
puts "=== ch0/ch1 dump done ==="
quit -f
