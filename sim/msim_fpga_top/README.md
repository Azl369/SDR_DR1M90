# FPGA_TOP Mode 9 2T2R LVDS RX 仿真

## 概述
在 ModelSim 中仿真 FPGA_TOP.v 的 Mode 9 2R2T LVDS 接收通路，
从 LVDS 引脚输入 → IOTRIBUF → BUFG → IDDR → lvds_rx_unpack_mode9 输出。

## 文件说明
| 文件 | 说明 |
|------|------|
| `anlogic_prim_stubs.v` | Anlogic DR1 原语行为级 stub (BUFG/IOTRIBUF/IDDR/ODDR/GCLK/GSR) |
| `anlogic_ip_stubs.v`   | Anlogic IP 核 stub (PLL/ChipWatcher/FIFO/ERAM) |
| `tb_fpga_top_lvds.sv`  | 顶层测试激励 |
| `run.tcl`               | ModelSim 编译/仿真脚本 |

## RTL 文件引用 (通过 ../../RTL/)
- FPGA_TOP.v, lvds_rx_unpack_mode9.v, FPGA_Reg.v
- DAC_Interface.v, ERAME_Interface.v, Burst_Control1.v
- prbs_generator_IQ.v, cdc_level_sync.v, cdc_pulse_toggle.v

## 运行方法
```bash
cd sim/msim_fpga_top
vsim -do run.tcl
```

## 测试模式
- **CMOS_LVDS=2, ANLOGIC_DR1**: LVDS 模式，DR1M90 平台
- **DDR 数据**: RX1 = 500·sin(2π·n/64), RX2 = 300·sin(2π·n/32)
- **Frame**: 1个周期高(RX1) + 1个周期低(RX2) 交替
- **DATA_CLK**: 61.44 MHz
- 通过 force 配置内部寄存器 (S_RESETB_FP, p0_dir, p1_dir, swap_port_sel, S_BBP_MODE)

## 预期结果
- frame_locked = 1
- frame_hist 交替 0011 / 1100
- RX1/RX2 valid 各输出 ~2000 个有效样本
- RX1_I/Q, RX2_I/Q 应为已知的正弦波形
