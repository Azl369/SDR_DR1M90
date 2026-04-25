create_clock -name {SYSCLK_50M} -period 20.000 -waveform {0.000 10.000} [get_ports {SYSCLK}]
create_clock -name {DATA_CLK_P} -period 16.276 -waveform {0.000 8.138} [get_ports {DATA_CLK_P}]

derive_clocks

# DATA_CLK_P 与 SYSCLK/其派生PLL时钟按异步处理
set_clock_groups -asynchronous \
  -group [get_clocks {DATA_CLK_P}] \
  -group [get_clocks {SYSCLK_50M}]
set_false_path -from [get_clocks {DATA_CLK_P}] -to [get_clocks "*u_DR1_PHY_PLL.clkc*"]
set_false_path -from [get_clocks "*u_DR1_PHY_PLL.clkc*"] -to [get_clocks {DATA_CLK_P}]

#set_false_path -to [get_cells {auto_created_cwc*}]
#set_false_path -to [get_cells {debug_hub_top*}]
