onerror {resume}
quietly WaveActivateNextPane {} 0

add wave -divider "=== LVDS Input ==="
add wave -format Logic  /tb_fpga_top_lvds/I_DATA_CLK_P
add wave -format Logic  /tb_fpga_top_lvds/I_RX_FRAME_P
add wave -radix hex     /tb_fpga_top_lvds/tb_p1_data
add wave -radix hex     /tb_fpga_top_lvds/tb_p0_data

add wave -divider "=== IDDR Output ==="
add wave -radix hex     /tb_fpga_top_lvds/dut/S_RX_PDATA12
add wave -format Logic  /tb_fpga_top_lvds/dut/S_RX_PFRAME
add wave -format Logic  /tb_fpga_top_lvds/dut/S_DATA_CLK_D0

add wave -divider "=== Unpack Mode9 ==="
add wave -radix decimal /tb_fpga_top_lvds/dut/S_unpack_rx1_i
add wave -radix decimal /tb_fpga_top_lvds/dut/S_unpack_rx1_q
add wave -format Logic  /tb_fpga_top_lvds/dut/S_unpack_rx1_valid
add wave -radix decimal /tb_fpga_top_lvds/dut/S_unpack_rx2_i
add wave -radix decimal /tb_fpga_top_lvds/dut/S_unpack_rx2_q
add wave -format Logic  /tb_fpga_top_lvds/dut/S_unpack_rx2_valid
add wave -radix binary  /tb_fpga_top_lvds/dut/S_unpack_frame_hist
add wave -format Logic  /tb_fpga_top_lvds/dut/S_unpack_frame_locked

add wave -divider "=== ADC_Interface ==="
add wave -radix decimal /tb_fpga_top_lvds/dut/S_adc_data_i
add wave -radix decimal /tb_fpga_top_lvds/dut/S_adc_data_q
add wave -format Logic  /tb_fpga_top_lvds/dut/S_adc_data_en
add wave -radix decimal /tb_fpga_top_lvds/dut/S_ch0_out_i
add wave -radix decimal /tb_fpga_top_lvds/dut/S_ch0_out_q
add wave -radix decimal /tb_fpga_top_lvds/dut/S_ch1_out_i
add wave -radix decimal /tb_fpga_top_lvds/dut/S_ch1_out_q
add wave -format Logic  /tb_fpga_top_lvds/dut/S_ch_data_en

add wave -divider "=== FIFO Control ==="
add wave -format Logic  /tb_fpga_top_lvds/dut/S_adc_fifo_reset
add wave -radix hex     /tb_fpga_top_lvds/dut/S_adc_chan_sel

WaveRestoreZoom {0 ps} {70 us}
configure wave -namecolwidth 300
configure wave -valuecolwidth 120
