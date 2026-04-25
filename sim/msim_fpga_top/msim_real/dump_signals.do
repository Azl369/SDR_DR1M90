onerror {resume}
dataset open vsim.wlf wlf0

set fp [open "dump_unpack_vs_adc.csv" w]
puts $fp "time,unpack_rx1_i,unpack_rx1_q,unpack_rx1_valid,unpack_rx2_i,unpack_rx2_q,unpack_rx2_valid,adc_data_i,adc_data_q,adc_data_en,ch0_out_i,ch0_out_q,ch1_out_i,ch1_out_q,ch_data_en,frame_locked"

# Sample every ~DATA_CLK period (16.276ns = 16276ps) from 500ns to 5000ns
for {set t 500000} {$t < 5000000} {incr t 16276} {
    set rx1i [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_unpack_rx1_i]
    set rx1q [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_unpack_rx1_q]
    set rx1v [examine -time $t -decimal wlf0:/tb_fpga_top_lvds/dut/S_unpack_rx1_valid]
    set rx2i [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_unpack_rx2_i]
    set rx2q [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_unpack_rx2_q]
    set rx2v [examine -time $t -decimal wlf0:/tb_fpga_top_lvds/dut/S_unpack_rx2_valid]
    set ai  [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_adc_data_i]
    set aq  [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_adc_data_q]
    set ae  [examine -time $t -decimal wlf0:/tb_fpga_top_lvds/dut/S_adc_data_en]
    set c0i [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_ch0_out_i]
    set c0q [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_ch0_out_q]
    set c1i [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_ch1_out_i]
    set c1q [examine -time $t -signed -decimal wlf0:/tb_fpga_top_lvds/dut/S_ch1_out_q]
    set ce  [examine -time $t -decimal wlf0:/tb_fpga_top_lvds/dut/S_ch_data_en]
    set fl  [examine -time $t -decimal wlf0:/tb_fpga_top_lvds/dut/S_unpack_frame_locked]
    puts $fp "$t,$rx1i,$rx1q,$rx1v,$rx2i,$rx2q,$rx2v,$ai,$aq,$ae,$c0i,$c0q,$c1i,$c1q,$ce,$fl"
}
close $fp
puts "=== dump done ==="
quit -f
