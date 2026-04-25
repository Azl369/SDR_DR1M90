# FPGA_TOP 时钟树结构 (CMOS_LVDS=2, ANLOGIC_DR1)

> 基于 `RTL/FPGA_TOP.v`, SDC: `TD/anlogic_sdr.sdc`
> 当前配置: `CMOS_LVDS = 2` (LVDS Mode 3/4/8/9), `ANLOGIC_DR1` 宏定义

---

## 1. 时钟源 (Input Pins)

| 输入引脚 | SDC约束名 | 频率 | 周期 | 说明 |
|---|---|---|---|---|
| `I_BOARD_CLK` (pin) | `SYSCLK_50M` | 50 MHz | 20.000 ns | 板载晶振，PLL参考源 |
| `I_DATA_CLK_P` (pin) | `DATA_CLK_P` | 61.44 MHz | 16.276 ns | GC080x LVDS数据时钟 |

> SDC 中这两个时钟组设为 **异步** (`set_clock_groups -asynchronous`)

---

## 2. 时钟域 A — 系统域 (SYS_CLK, 250 MHz)

### 2.1 来源

```
I_BOARD_CLK (50 MHz)
    └─ PLLF9F0D0P0_0  SYS_CLK_U  (Line 965)
        ├─ clk0_out → O_SYS_CLK       250 MHz  系统主时钟
        ├─ clk1_out → S_FIR_CLK       200 MHz  FIR滤波器时钟 (当前未使用)
        ├─ clk2_out → S_DLY_CLK       200 MHz  IDELAY参考 / 1ms定时器
        └─ lock     → S_sys_clk_lock
```

### 2.2 去向

| 时钟信号 | 频率 | 使用模块 | 端口名 | 行号 |
|---|---|---|---|---|
| **O_SYS_CLK** | 250M | `FPGA_Reg_U` | `.I_sys_clk` | 1148 |
| | | `Burst_Control_U` | `.I_sys_clk` | 1463 |
| | | `ERAME_Interface_U` | `.I_sys_clk`, `.I_sys_clk1` | 1579-1580 |
| | | `ADC_Interface_U` | `.I_sys_clk` | 1616 |
| | | `DAC_Interface_U` | `.I_sys_clk` | 1788 |
| | | `FILTER_TOP_U` (已注释) | `.I_sys_clk` | 1838 |
| **S_FIR_CLK** | 200M | — | (当前无模块使用) | — |
| **S_DLY_CLK** | 200M | 1ms计时器逻辑 | `always@(posedge S_DLY_CLK)` | 1019, 1035 |
| | | `cdc_pulse_toggle` | `.src_clk` | 1055 |
| | | (非DR1) IDELAYCTRL | `.REFCLK` | 932 |

---

## 3. 时钟域 B — 数据域 / BBP域 (DATA_CLK, 61.44 MHz)

### 3.1 完整路径

```
I_DATA_CLK_P (LVDS pin, 61.44 MHz)
    │
    ├─ DR1_LOGIC_DYNAMIC_IDELAY  U_DATA_CLK_IDELAY  (Line 674)
    │   .i        = I_DATA_CLK_P          ← 直连 pin
    │   .indly_en = 1'b1
    │   .in_dly   = S_CNTVALUEIN1[4:0]   ← 固件 reg 0x2C 控制, 0~31 tap
    │   .o        = S_DATA_CLK_IDELAY_OUT
    │
    ├─ DR1_LOGIC_BUFG  DR1_LOGIC_BUFG_RX_CLK  (Line 681)
    │   .i = S_DATA_CLK_IDELAY_OUT
    │   .o = S_DATA_CLK                   ← 第一级全局缓冲
    │
    ├─ assign S_RX_PCLK = S_DATA_CLK      (Line 874)
    │
    ├─ assign S_DATA_CLK_D = S_RX_PCLK    (Line 927, DR1分支)
    │
    └─ DR1_LOGIC_BUFG  BUFG_inst           (Line 977)
        .i = S_DATA_CLK_D
        .o = S_DATA_CLK_D0                ← ★ BBP主时钟 ★
```

### 3.2 信号汇总

| 信号 | 位置 | 说明 |
|---|---|---|
| `I_DATA_CLK_P` | 输入pin | GC080x DATA_CLK, LVDS差分 |
| `S_DATA_CLK_IDELAY_OUT` | IDELAY输出 | 经动态延时后 |
| `S_DATA_CLK` | 第一级BUFG输出 | IDDR采样参考时钟 (ChipWatcher clk) |
| `S_RX_PCLK` | 别名 | = S_DATA_CLK |
| `S_DATA_CLK_D` | 别名 | = S_RX_PCLK (DR1直连, 非DR1经IDELAYE2) |
| `S_DATA_CLK_D0` | 第二级BUFG输出 | **BBP主时钟**, 驱动ADC/DAC/Burst/QEC |

### 3.3 去向

| 时钟信号 | 使用模块 | 端口名 | 行号 |
|---|---|---|---|
| **S_DATA_CLK_D0** | `ChipWatcher_0` | `.clk` | 513 |
| | `ADC_Interface_U` | `.I_bbp_clk` | 1618 |
| | `DAC_Interface_U` | `.I_bbp_clk` | 1790 |
| | `cdc_pulse_toggle` | `.dest_clk` | 1059 |
| | 1ms计数器逻辑 | `always@(posedge S_DATA_CLK_D0)` | 1093 |
| **S_DATA_CLK** | LVDS IO原语 | IDDR采样 (ADC_Interface内部) | — |

---

## 4. 时钟域 C — QEC域 (S_QEC_CLK_tmp, MUX选择)

### 4.1 来源

**CLOCK_Phase PLL** — 已注释掉 (Line 999~1006)
- 原计划: `S_DATA_CLK_D` → PLL → `S_DATA_CLK_D0`(250M,0°), `S_QEC_CLK`(125M,90°), `S_DATA_CLK_D1`(62.5M,90°)
- 当前状态: `assign S_data_clk_lock = 1'b1` 强制锁定

**二级GCLK MUX** (LVDS_3489_2, Line 1950):

```
                    S_clk_sel[1]
                        │
           ┌────────────┤
           │    DR1_PHY_GCLK u_gclk_mux_lvl1  (Line 1978)
           │    clkin[0] = S_DATA_CLK_D1  (PLL已关, 悬空)
           │    clkin[1] = S_DATA_CLK_D0
           │    → S_QEC_CLK_tmp1
           │
           │            S_clk_sel[0]
           │                │
           └───►  DR1_PHY_GCLK u_gclk_mux_lvl0  (Line 1985)
                  clkin[0] = S_QEC_CLK     (PLL已关, 悬空)
                  clkin[1] = S_QEC_CLK_tmp1
                  → S_QEC_CLK_tmp          ← ★ QEC时钟输出 ★
```

> **实际运行时**: PLL关闭, `S_clk_sel` 应选 `D0` 路径, 即 `S_QEC_CLK_tmp ≈ S_DATA_CLK_D0` (61.44 MHz)

### 4.2 去向

| 时钟信号 | 使用模块 | 端口名 | 行号 |
|---|---|---|---|
| **S_QEC_CLK_tmp** | `ADC_Interface_U` | `.I_qec_clk` | 1619 |
| | `DAC_Interface_U` | `.I_qec_clk` | 1791 |
| | `U0_rx_qec_blind_est` (已注释) | `.clk`, `.fsm_clk` | 1872 |
| | `U1_rx_qec_blind_est` (已注释) | `.clk`, `.fsm_clk` | 1897 |

---

## 5. TX回发时钟 (S_FB_CLK)

```
DAC_Interface_U
    .O_FB_CLK → S_FB_CLK (61.44 MHz, DAC内部生成)
        │
        └─ (DR1) assign O_FB_CLK_P = S_FB_CLK   (Line 647)
                 assign O_FB_CLK_N = 1'b0
           (非DR1) OBUFDS → O_FB_CLK_P/N         (Line 887)
```

→ 输出到 GC080x 的 FB_CLK 引脚，用于TX LVDS同步

---

## 6. 跨时钟域 (CDC) 处理

| 源域 | 目标域 | 信号 | 方法 | 行号 |
|---|---|---|---|---|
| S_DLY_CLK (200M) | S_DATA_CLK_D0 (61.44M) | `S_1ms_en` → `S_dataclk_1ms_en` | `cdc_pulse_toggle` | 1053 |
| S_DATA_CLK_D0 | O_SYS_CLK | `S_dataclk_1ms_cnt` → `S_sysclk_1ms_cnt` | 双级DFF同步 | 1096~1120 |

---

## 7. 时钟树总览图

```
I_BOARD_CLK (50M pin)
    └── PLL SYS_CLK_U
         ├── O_SYS_CLK (250M) ──→ FPGA_Reg / Burst_Control / ERAME / ADC_Interface / DAC_Interface
         ├── S_FIR_CLK (200M) ──→ (未使用)
         └── S_DLY_CLK (200M) ──→ 1ms定时器 ──CDC──→ S_DATA_CLK_D0域

I_DATA_CLK_P (61.44M pin)
    └── DYNAMIC_IDELAY (tap=reg 0x2C)
         └── BUFG #1 → S_DATA_CLK ──→ IDDR采样 / ChipWatcher_clk
              └── assign S_DATA_CLK_D = S_DATA_CLK
                   └── BUFG #2 → S_DATA_CLK_D0 ──→ ADC_Interface(bbp) / DAC_Interface(bbp) / Burst_Control
                                      └── GCLK MUX → S_QEC_CLK_tmp ──→ ADC(qec) / DAC(qec) / QEC模块

DAC_Interface_U
    └── S_FB_CLK (61.44M) ──→ O_FB_CLK_P pin → GC080x
```

---

## 8. RX数据通路跨时钟域详解 (CMOS_LVDS=2, BBP_MODE=4, FDD 2R2T)

### 8.1 总体架构

```
                ┌─ BBP时钟域 (I_bbp_clk = S_DATA_CLK_D0, 61.44MHz) ─┐   ┌── SYS时钟域 (I_sys_clk = O_SYS_CLK, 250MHz) ──────────────┐
                │                                                     │   │                                                             │
  GC080x LVDS   │  IDDR → 帧解析 → CH0/CH1拆分 → 延迟链 → 通道合并    │   │   FIFO50读侧 → 数据解包 → FIFO64组装 → FIFO64 → Burst_Control │
  DATA[11:0]   ──┤                                     ↓              │   │       ↑                                        → AXI HP     │
  FRAME         │                              FIFO50 写侧            ├───┤───────┘                                                      │
                │                        (异步FIFO - 唯一CDC点)        │   │                                                             │
                └─────────────────────────────────────────────────────┘   └─────────────────────────────────────────────────────────────┘
```

### 8.2 阶段一: LVDS采样 → 帧解析 → IQ提取 (BBP域, 61.44 MHz)

**时钟**: `I_bbp_clk` = `S_DATA_CLK_D0`

```
I_P0_DATA[11:0] (IDDR输出, DDR采样)
    │
    ├─ S_P0_DATA_P[11:0]  (上升沿采样)         ← ADC_Interface Line ~290
    ├─ S_P0_DATA_N[11:0]  (下降沿采样)
    │
    ├─ S_RX_FRAME[3:0]    (帧指示, 4拍历史)     ← Line ~305
    ├─ S_RX_FRAME_6bit[5:0] (6拍历史)
    │
    ├─ Mode 4 (BBP_MODE=4'b0100, FDD 2R2T):
    │   ├─ S_RX_FRAME_6bit == 6'b001111 (=15)   → CH0: I=S_P0_DATA_I, Q=S_P0_DATA_Q
    │   │   S_fifo_write_data_i = {4'b1, I[11:0]}    ← bit[15]=1 标记有效
    │   │   S_fifo_write_data_q = {4'b0, Q[11:0]}    ← bit[13]=0 标记CH0
    │   │
    │   └─ S_RX_FRAME_6bit == 6'b110000 (=-16)  → CH1: I=S_P0_DATA_I, Q=S_P0_DATA_Q
    │       S_fifo_write_data_i = {4'b1, I[11:0]}
    │       S_fifo_write_data_q = {4'h2, Q[11:0]}    ← bit[13]=1 标记CH1
    │
    ├─ S_fifo0_write_en (CH0写使能)  ← S_capture_en & S_adc_chan_sel[0] & frame==15
    ├─ S_fifo1_write_en (CH1写使能)  ← S_capture_en & S_adc_chan_sel[1] & frame==-16
    └─ S_fifo_write_en  (总写使能)   ← CH0 或 CH1 任一命中
```

### 8.3 阶段二: 通道合并 + 延迟对齐 (BBP域)

**时钟**: `I_bbp_clk`

```
CH0路径:
  S_fifo0_write_en → dff0 → S_fifo0_write_en_dff0
  S_fifo0_write_data_i/q → dff0 链 (可选0~7拍延迟, 当前用dff0)

CH1路径:
  S_fifo1_write_en → dff0 → S_fifo1_write_en_dff0
  S_fifo1_write_data_i/q → dff0 链 (同上)

合并:
  S_fifo_write_en_tmp = S_fifo0_write_en_dff0 | S_fifo1_write_en_dff0   ← Line 1439
  S_fifo_write_data_i_tmp = (CH0有效? CH0_I : CH1_I)                     ← Line 1492
  S_fifo_write_data_q_tmp = (CH0有效? CH0_Q : CH1_Q)                     ← Line 1492
```

> FDD 2R2T 模式下 CH0/CH1 交替出现, 每个 DATA_CLK 周期只有一个通道有效

### 8.4 阶段三: ★ FIFO50 — 异步FIFO (唯一CDC点) ★

**实例**: `DR1_SOFT_FIFO50 FIFO_50_U1` (Line 1594)

```
                      ┌────────────────────────────────┐
   BBP域 (61.44MHz)   │       FIFO50 (异步FIFO)         │   SYS域 (250MHz)
                      │                                │
   di[49:0] ────────→ │  写指针(Gray) ──→ 同步器 ──→    │ ────→ dout[49:0]
   we ──────────────→ │                                │ ←──── re
   clkw=I_bbp_clk ──→ │  深度: 512 words               │ ←── clkr=I_sys_clk
                      │  宽度: 50 bits                  │ ──→ rdusedw[7:0]
                      └────────────────────────────────┘
```

**写端数据打包** (50-bit):
```
di[49:0] = {18'b0, S_ensm_pin_control[1:0], S_fifo_write_data_q_tmp[13:0], S_fifo_write_data_i_tmp[15:0]}
             ↑          ↑                      ↑                                ↑
           填充     ENSM控制引脚          Q[13]=CH标记, Q[12:0]=数据        {1,I[11:0]}=数据+有效标记
```

**读端控制** (SYS域, Line 1764):
```verilog
// 当FIFO中积累 >40 个字 才开始读取 (吸收时钟频率差和突发抖动)
if((S_rd_data_count > 8'd40) & I_READ_EN)
    S_data_fifo_read_en <= 1'b1;
else
    S_data_fifo_read_en <= 1'b0;

S_data_fifo_data_en <= S_data_fifo_read_en;  // 读使能延迟1拍 = 数据有效
```

### 8.5 阶段四: 数据解包 (SYS域, 250 MHz)

**时钟**: `I_sys_clk`

```
S_data_fifo_data[49:0] (FIFO50输出)
    │
    ├─ S_data_i[15:0]     = data[15:0]                          ← I通道 (含bit15有效标记)
    ├─ S_data_q[15:0]     = {data[31:30], 1'b0, data[28:16]}   ← Q通道 (bit29=通道选择)
    ├─ S_data_en           = S_data_fifo_data_en                 ← 数据有效
    └─ S_data_ch0_ch1      = data[29]                            ← 0=CH0, 1=CH1
```

### 8.6 阶段五: FIFO64组装 (SYS域, 250 MHz)

**时钟**: `I_sys_clk`

FDD 2R2T 双通道模式 (BBP_MODE=4'b0100, adc_chan_sel=2'b11):

```
第1拍: CH0到达 (S_data_ch0_ch1=0)
    S_fifo64_write_flag ← 1  (标记: 已收到CH0)
    S_fifo64_write_data ← {S_data_q, S_data_i, old[63:32]}
                          即: [31:0]=CH0_Q+CH0_I, [63:32]=上次残留

第2拍: CH1到达 (S_data_ch0_ch1=1)
    S_fifo64_write_flag ← 0
    S_fifo64_write_data ← {S_data_q, S_data_i, CH0_Q, CH0_I}
                          即: [63:32]=CH1_Q+CH1_I, [31:0]=CH0_Q+CH0_I
    S_fifo64_write_en   ← 1  ← ★ 两个通道凑齐, 写入FIFO64 ★
```

**最终64-bit打包格式**:
```
[63:48] = CH1_Q[15:0]    → 实际: {2'b高位, 1'b0, CH_sel, Q[11:0]}
[47:32] = CH1_I[15:0]    → 实际: {4'b0001, I[11:0]}
[31:16] = CH0_Q[15:0]
[15: 0] = CH0_I[15:0]
```

### 8.7 阶段六: FIFO64 — 同步弹性缓冲 (SYS域内, 非CDC)

**实例**: `Soft_FIFO_64 FIFO_64_U1` (Line 2267)

```
clkw = I_sys_clk (250MHz)  ──→ FIFO64 ──→  clkr = I_sys_clk (250MHz)
                                 ↑                    ↓
                        S_fifo64_write_en    I_fifo64_read_en (来自Burst_Control)
                        S_fifo64_write_data  O_fifo64_read_data[63:0]
```

> **不是CDC**, 读写同时钟域。作用: 解耦ADC数据到达节奏与AXI突发传输节奏。

### 8.8 阶段七: Burst_Control → AXI HP (SYS域)

**时钟**: `I_sys_clk` = `O_SYS_CLK`

```
Burst_Control_U (Line 1462):
    .I_sys_clk          = O_SYS_CLK (250MHz)
    .O_adc_read_en      → S_fifo64_read_en      (控制FIFO64读)
    .I_adc_data         ← S_fifo64_read_data    (64-bit IQ数据)
    .I_adc_data_en      ← S_fifo64_read_data_en
    .I_adc_unread_count ← S_fifo64_data_rx_count

    → AXI HP Master → DDR
```

### 8.9 支路: O_ch0/ch1_data_i/q 输出 (SYS域)

```
S_fifo64_write_data[63:0] (FIFO64写入数据)
    │
    ├─ O_ch0_data_i = S_fifo64_write_data[11: 0]    ← Line 2331
    ├─ O_ch0_data_q = S_fifo64_write_data[27:16]
    ├─ O_ch1_data_i = S_fifo64_write_data[43:32]
    ├─ O_ch1_data_q = S_fifo64_write_data[59:48]
    └─ O_ch_data_en = S_fifo64_write_en

    → FPGA_TOP: S_ch0_out_i/q, S_ch1_out_i/q, S_ch_data_en
    → rx_qec_blind_est (已注释)
```

> 这些输出是组合逻辑直出, 与FIFO64写入同时有效, 时钟域为 **I_sys_clk (250MHz)**

---

## 9. 完整跨域数据流一览

```
  BBP域 (61.44 MHz)                               SYS域 (250 MHz)
 ┌─────────────────────┐                        ┌────────────────────────────────────────────┐
 │                     │                        │                                            │
 │  GC080x LVDS DDR    │                        │                                            │
 │       ↓             │                        │                                            │
 │  IDDR 采样          │                        │                                            │
 │       ↓             │                        │                                            │
 │  帧解析 (FRAME)     │                        │                                            │
 │       ↓             │                        │                                            │
 │  CH0/CH1 提取       │                        │                                            │
 │       ↓             │    ╔═══════════════╗    │                                            │
 │  数据+通道标记打包   │──→ ║  FIFO50(异步)  ║──→│  FIFO50读侧 (rdcnt>40启动)                  │
 │  (50-bit)           │    ║  512×50 bit   ║    │       ↓                                    │
 │                     │    ╚═══════════════╝    │  数据解包 → S_data_i/q/en                   │
 │                     │                        │       ↓                                    │
 │                     │                        │  FIFO64组装 (CH0+CH1→64bit)                 │
 │                     │                        │       ↓              ↓                      │
 │                     │                        │  FIFO64(同步)    O_ch0/1_data_i/q           │
 │                     │                        │       ↓         (ChipWatcher抓取点)         │
 │                     │                        │  Burst_Control                              │
 │                     │                        │       ↓                                    │
 │                     │                        │  AXI HP → DDR                              │
 │                     │                        │                                            │
 └─────────────────────┘                        └────────────────────────────────────────────┘
```

**关键结论**: 整个RX通路只有 **一个CDC点 = FIFO50 异步FIFO**。FIFO50 之后的所有逻辑(包括FIFO64、Burst_Control、O_ch0/1_data_i/q输出)全部运行在 SYS 250MHz 时钟域。

---

## 10. TX数据通路跨时钟域详解 (CMOS_LVDS=2, BBP_MODE=4, FDD 2R2T)

### 10.1 总体架构

```
  SYS时钟域 (I_sys_clk = O_SYS_CLK, 250MHz)          BBP时钟域 (I_bbp_clk = S_DATA_CLK_D0, 61.44MHz)
 ┌───────────────────────────────────────────┐       ┌─────────────────────────────────────────────────────────┐
 │                                           │       │                                                         │
 │  DDR ← AXI HP0 ← Burst_Control1          │       │                                                         │
 │       ↓                                   │       │                                                         │
 │  O_dac_data[63:0] (64-bit)               │       │                                                         │
 │       ↓                                   │       │                                                         │
 │  FIFO64_32_U (异步FIFO, 64→32宽度转换)    ├───→───┤  FIFO64_32读侧 → S_data_fifo_data2[31:0]               │
 │       ↓                                   │       │       ↓                                                 │
 │  数据源MUX (I_sys_clk域):                  │       │  数据源选择 → S_data_fifo_data[31:0]                    │
 │    ├─ RX_LOOP (I_data_i/q)               │       │       ↓                                                 │
 │    ├─ DDS / Counter / PRBS               │       │  LVDS组帧 (S_P1_DATA24, S_P1_FRAME)                     │
 │    └─ TX_BRAM (I_data1_i/q)              │       │       ↓                                                 │
 │       ↓                                   │       │  ODDR序列化 → O_P1_DATA12[11:0] + O_P1_FRAME           │
 │  FIFO50_U0 (CH0, 异步FIFO) ──────────────├───→───┤  FIFO50读侧 → S_data_fifo_data0[31:0]                   │
 │  FIFO50_U1 (CH1, 异步FIFO) ──────────────├───→───┤  FIFO50读侧 → S_data_fifo_data1[31:0]                   │
 │                                           │       │       ↓                                                 │
 │  CDC控制信号:                               │       │  FB_CLK ODDR → O_TX_CLK (61.44MHz)                     │
 │    I_FB_CLK_EN ──cdc_level_sync──────────├───→───┤  s_FB_CLK_EN                                            │
 │    I_TX_FRAME_EN ──cdc_level_sync────────├───→───┤  s_TX_FRAME_EN                                          │
 │                                           │       │                                                         │
 └───────────────────────────────────────────┘       └─────────────────────────────────────────────────────────┘
```

### 10.2 阶段一: DDR → AXI HP → Burst_Control1 (SYS域, 250 MHz)

**时钟**: `I_sys_clk` = `O_SYS_CLK`

```
Burst_Control1 Burst_Control_U (Line 1462):
    .I_sys_clk          = O_SYS_CLK (250MHz)
    .I_HP0_Address_tx   = S_HP0_Address_Base        ← TX DDR基地址
    .I_wr_len_tx        = S_HP0_WR_LEN / 2          ← TX数据长度

    状态机: RDATA 状态
        O_dac_data[63:0]    <= S_axi_rdata            ← AXI读数据直出 (Line 583)
        O_dac_data_en       <= S_axi_rready & S_axi_rvalid

    → S_dac_data3[63:0], S_dac_data3_en              ← FPGA_TOP Line 1485-1486
```

> DDR中TX数据的64-bit打包格式: `{CH1_Q[15:0], CH1_I[15:0], CH0_Q[15:0], CH0_I[15:0]}`

### 10.3 阶段二: 数据源选择 + FIFO写入 (SYS域, 250 MHz)

**时钟**: `I_sys_clk`

DAC_Interface 内部数据源MUX (`I_dac_control` 控制, Line 131):

```
I_dac_control[2:0] 选择:
  ├─ 1xx: RX_LOOP  → S_dac_i/q_data = I_data_i/q (来自RX ADC通路, 经filter或bypass)
  ├─ 000: DDS      → S_dac_i/q_data = I_dac_test  (固定测试值)
  ├─ 001: Counter  → S_dac_i/q_data = 递增/递减计数器
  ├─ 010: PRBS     → S_dac_i/q_data = PRBS15生成器
  └─ 011: TX_BRAM  → S_dac_i/q_data = I_data1_i/q (来自FPGA内部BRAM)
```

**FIFO50双通道写入** (Line 206-261, ANLOGIC_DR1):

```
FIFO50_U0 (CH0):
    .di     = {18'b0, S_dac_q_data[15:0], S_dac_i_data[15:0]}    ← 50-bit打包
    .clkw   = I_sys_clk (250MHz)
    .clkr   = I_bbp_clk (61.44MHz)
    .we     = S_dac_iq_en & (~S_ch0_ch1_int)                      ← CH0写使能
    .re     = S_data_fifo_read_en & (~S_fifo_sel)                  ← CH0读使能

FIFO50_U1 (CH1):
    .di     = {18'b0, S_dac_q_data[15:0], S_dac_i_data[15:0]}    ← 同上
    .clkw   = I_sys_clk (250MHz)
    .clkr   = I_bbp_clk (61.44MHz)
    .we     = S_dac_iq_en & ( S_ch0_ch1_int)                      ← CH1写使能
    .re     = S_data_fifo_read_en & ( S_fifo_sel)                  ← CH1读使能
```

> **与RX不同**: TX方向 FIFO50 写端=SYS域(250MHz), 读端=BBP域(61.44MHz), 即 **SYS→BBP**。
> RX方向则相反: 写端=BBP域, 读端=SYS域, 即 **BBP→SYS**。

**FIFO64_32_U (DDR专用路径)** (Line 276-292):

```
Soft_FIFO_64 FIFO_64_32_U:
    .di     = {I_data2[31:0], I_data2[63:32]}                     ← 交换高低32-bit
    .clkw   = I_sys_clk (250MHz)
    .clkr   = I_bbp_clk (61.44MHz)
    .we     = I_data2_en
    .re     = S_data_fifo_read_en
    .dout   = S_data_fifo_data2[31:0]                              ← 32-bit输出 (宽度转换)
```

> FIFO64_32_U 同时做 **CDC + 宽度转换** (64-bit@250MHz → 32-bit@61.44MHz)

### 10.4 阶段三: ★ CDC — 三路异步FIFO (SYS→BBP) ★

| FIFO实例 | 类型 | 位宽 | 写时钟 | 读时钟 | 用途 |
|---|---|---|---|---|---|
| `FIFO_50_U0` | `DR1_SOFT_FIFO50` | 50-bit | 250MHz | 61.44MHz | CH0 TX IQ数据 |
| `FIFO_50_U1` | `DR1_SOFT_FIFO50` | 50-bit | 250MHz | 61.44MHz | CH1 TX IQ数据 |
| `FIFO_64_32_U` | `Soft_FIFO_64` | 64→32-bit | 250MHz | 61.44MHz | DDR TX数据 (宽度转换) |

> **读启动条件** (BBP域, Line 339):
> - 非DDR源: `S_rd_data_count >= 20` 或 `S_rd_data_count1 >= 20`
> - DDR源: `S_fifo64_rd_data_count >= 400`

### 10.5 阶段四: 读周期计数器 + 数据选择 (BBP域, 61.44 MHz)

**时钟**: `I_bbp_clk`

**S_read_cycle[2:0]**: 自由递增计数器 (Line 353), 从 `S_data_fifo_read_begin=1` 开始连续计数。

**Mode 4 FIFO读使能** (LVDS_3489_2分支, Line 449):

```
BBP_MODE = 4'b0100:
  非RX_LOOP模式:
    S_data_fifo_read_en = (S_read_cycle[1:0] == 2'b00)   ← 每4个BBP周期读一次
  RX_LOOP + 双通道:
    S_data_fifo_read_en = (cycle==00) || (cycle==10)      ← 每4个周期读两次 (CH0+CH1)
```

**FIFO选择** (S_fifo_sel, Line 462):

```
RX_LOOP + dac_chan_sel=2'b11:
    cycle==00 → S_fifo_sel=0 (读CH0 FIFO50_U0)
    cycle==10 → S_fifo_sel=1 (读CH1 FIFO50_U1)
非RX_LOOP:
    S_fifo_sel=0 (始终读CH0, 因为非环回时数据源内部已做通道选择)
```

**数据合并** (BBP域, Line 507):

```
S_data_fifo_data3[31:0]:                       ← 优化时序用中间寄存器
    DDR源:   S_data_fifo_data2                  ← FIFO64_32输出
    CH0读后: S_data_fifo_data0[31:0]            ← FIFO50_U0输出
    CH1读后: S_data_fifo_data1[31:0]            ← FIFO50_U1输出

S_data_fifo_data[31:0]:                        ← ★最终组帧输入★
    QEC路径: S_data_qec_fifo_data[31:0]        ← (已注释, 当前未使用)
    其他:    同 S_data_fifo_data3 逻辑
```

> `S_data_fifo_data[31:0]` 格式: `{Q[15:0], I[15:0]}`

### 10.6 阶段五: LVDS组帧 — Mode 4 DDR输出 (BBP域, 61.44 MHz)

**时钟**: `I_bbp_clk`

**S_P1_DATA24[23:0] 生成** (LVDS_3489分支, Line 696):

Mode 4 (FDD 2R2T) 组帧, 每4个BBP周期一轮:

```
S_read_cycle[1:0]:
  2'b11 (cycle 3): CH0上半字  → S_P1_DATA24 = {6'd0, Q[11:6], 6'd0, I[11:6]}
  2'b00 (cycle 0): CH0下半字  → S_P1_DATA24 = {6'd0, Q[ 5:0], 6'd0, I[ 5:0]}
  2'b01 (cycle 1): CH1上半字  → S_P1_DATA24 = {6'd0, Q[11:6], 6'd0, I[11:6]}
  2'b10 (cycle 2): CH1下半字  → S_P1_DATA24 = {6'd0, Q[ 5:0], 6'd0, I[ 5:0]}
```

> 12-bit IQ 分两拍传输: 先高6位, 后低6位。
> `dac_chan_sel` 控制通道屏蔽: `sel[0]=0`→CH0输出0, `sel[1]=0`→CH1输出0

**TX_FRAME 生成** (Line 714-716):

```
Mode 4: S_P1_FRAME = (S_read_cycle[1] == S_read_cycle[0])
    cycle 00 → FRAME=1
    cycle 01 → FRAME=0
    cycle 10 → FRAME=0
    cycle 11 → FRAME=1
    
    → FRAME 模式: 1,0,0,1, 1,0,0,1, ...
      对应数据:   CH0L, CH1H, CH1L, CH0H, ...
```

> FRAME使能条件: `r_TX_FRAME_EN` (由 `s_TX_FRAME_EN` CDC同步后, 在 cycle==2 时锁存)
> 且需 `S_data_fifo_data_en[1]` 或 `S_data_fifo_data_en[2]` 为高 (表示FIFO已开始读出有效数据)

### 10.7 阶段六: ODDR序列化 → LVDS输出 (BBP域, 61.44 MHz)

**时钟**: `I_bbp_clk`

**ANLOGIC_DR1 ODDR** (LVDS_3489_1分支, Line 1397):

12个 `DR1_LOGIC_ODDR` 实例, 每个对应一条 LVDS 数据线:

```
对于每个数据引脚 O_P1_DATA12[n]:
    无swap (swap_port_sel=0):
        上升沿 (d0) = S_P1_DATA24[n]      ← 低12位 (I通道部分)
        下降沿 (d1) = S_P1_DATA24[n+12]   ← 高12位 (Q通道部分)
    有swap (swap_port_sel=1):
        上升沿 (d0) = S_P1_DATA24[对调位]
        下降沿 (d1) = S_P1_DATA24[对调位+12]
```

> `swap_port_sel`: P0/P1端口对调, 用于PCB布局适配

**FRAME ODDR**:
```
ODDR_TX_FRAME_P:
    d0 = S_P1_FRAME
    d1 = (BBP_MODE==4'b1000) ? 1'b0 : S_P1_FRAME     ← Mode 8 时下降沿=0, 其他模式上下沿相同
```

**FB_CLK ODDR** (Line 1530):
```
ODDR_TX_CLK_P:
    d0 = 1'b1 & s_FB_CLK_EN      ← 上升沿=1 (使能时)
    d1 = 1'b0 & s_FB_CLK_EN      ← 下降沿=0 (始终)
    clk = I_bbp_clk (61.44MHz)
    → 输出 O_TX_CLK = 50%占空比 61.44MHz 方波 (s_FB_CLK_EN=1时)
```

### 10.8 阶段七: FPGA_TOP 引脚映射 (LVDS_3489, ANLOGIC_DR1)

**时钟**: 组合逻辑 / IO原语

**双向IO三态缓冲** (Line 688-701):

```
P1端口 (I_RX_D*_P, 6条数据线):
    DR1_LOGIC_IOTRIBUF IOTRIBUF_RX* (
        .o(S_RX_D[11:6]),           ← RX时: 读入数据
        .io(I_RX_D*_P),             ← 双向IO pad
        .i(S_TX_PDATA12[11:6]),     ← TX时: 输出数据 (ODDR输出)
        .t(p1_dir_sel)              ← 方向: 1=输入(RX), 0=输出(TX)
    );

P0端口 (O_TX_D*_P, 6条数据线):
    DR1_LOGIC_IOTRIBUF IOTRIBUF_TX* (
        .o(S_RX_D[5:0]),            ← RX时: 读入数据
        .io(O_TX_D*_P),             ← 双向IO pad
        .i(S_TX_PDATA12[5:0]),      ← TX时: 输出数据 (ODDR输出)
        .t(p0_dir_sel)              ← 方向: 1=输入(RX), 0=输出(TX)
    );
```

> **端口交换**: `p0_dir_sel = swap_port_sel ? p1_dir : p0_dir`
> `p0_dir/p1_dir` 由 `FPGA_Reg_U` 根据 TXNRX 状态生成

**FB_CLK + TX_FRAME 引脚**:
```
assign O_TX_FRAME_P = S_TX_PFRAME;     ← DAC_Interface ODDR_TX_FRAME_P 输出
assign O_FB_CLK_P   = S_FB_CLK;        ← DAC_Interface ODDR_TX_CLK_P 输出 (Line 647)
```

### 10.9 TX CDC处理汇总

| 源域 | 目标域 | 信号 | 方法 | 位宽 | 行号(DAC_Interface) |
|---|---|---|---|---|---|
| SYS(250M) | BBP(61.44M) | TX CH0 IQ数据 | `DR1_SOFT_FIFO50` FIFO_50_U0 | 50-bit | 206 |
| SYS(250M) | BBP(61.44M) | TX CH1 IQ数据 | `DR1_SOFT_FIFO50` FIFO_50_U1 | 50-bit | 229 |
| SYS(250M) | BBP(61.44M) | DDR TX数据 (64→32) | `Soft_FIFO_64` FIFO_64_32_U | 64→32-bit | 276 |
| SYS(250M) | BBP(61.44M) | FB_CLK使能 | `cdc_level_sync` (4级DFF) | 1-bit | 698 |
| SYS(250M) | BBP(61.44M) | TX_FRAME使能 | `cdc_level_sync` (4级DFF) | 1-bit | 707 |

> **TX方向CDC全部为 SYS→BBP**, 与RX方向(BBP→SYS)正好相反。无BBP→SYS反向数据路径。

---

## 11. TX完整跨域数据流一览

```
  SYS域 (250 MHz)                                BBP域 (61.44 MHz)
 ┌──────────────────────────────────────┐       ┌───────────────────────────────────────────────────┐
 │                                      │       │                                                   │
 │  DDR → AXI HP0 → Burst_Control1     │       │                                                   │
 │       ↓                              │       │                                                   │
 │  O_dac_data[63:0] (RDATA状态)        │       │                                                   │
 │       ↓                              │       │                                                   │
 │  ╔═══════════════════╗               │       │                                                   │
 │  ║ FIFO64_32(异步CDC)║ ─────────────┼───→───┤  S_data_fifo_data2[31:0]                          │
 │  ║ 64b→32b宽度转换   ║               │       │       ↓                                           │
 │  ╚═══════════════════╝               │       │                                                   │
 │                                      │       │                                                   │
 │  数据源MUX:                            │       │                                                   │
 │  RX_LOOP/DDS/PRBS/BRAM              │       │                                                   │
 │       ↓                              │       │                                                   │
 │  S_dac_i/q_data (16-bit)            │       │                                                   │
 │       ↓                              │       │                                                   │
 │  ╔═══════════════╗                   │       │                                                   │
 │  ║ FIFO50_U0(CH0)║ ────────────────┼───→───┤  S_data_fifo_data0[31:0]                          │
 │  ║ FIFO50_U1(CH1)║ ────────────────┼───→───┤  S_data_fifo_data1[31:0]                          │
 │  ╚═══════════════╝                   │       │       ↓                                           │
 │                                      │       │  数据源选择 → S_data_fifo_data[31:0]              │
 │  CDC控制:                              │       │       ↓                                           │
 │  I_FB_CLK_EN ──cdc_level_sync───────┼───→───┤  Mode4组帧: {Q高6,I高6} / {Q低6,I低6}             │
 │  I_TX_FRAME_EN ──cdc_level_sync─────┼───→───┤       ↓                                           │
 │                                      │       │  ODDR 12路 DDR序列化 @ 61.44MHz                   │
 │                                      │       │       ↓                                           │
 │                                      │       │  O_TX_D[5:0] + I_RX_D[5:0] → GC080x LVDS TX      │
 │                                      │       │  O_TX_FRAME_P  → GC080x TX_FRAME                 │
 │                                      │       │  O_FB_CLK_P    → GC080x FB_CLK (50%占空比)        │
 │                                      │       │                                                   │
 └──────────────────────────────────────┘       └───────────────────────────────────────────────────┘
```

**关键结论**: TX通路共有 **三个CDC点**: FIFO50_U0(CH0) + FIFO50_U1(CH1) + FIFO64_32_U(DDR), 全部方向为 **SYS(250MHz) → BBP(61.44MHz)**。另有2个单比特控制信号(FB_CLK_EN, TX_FRAME_EN)通过 `cdc_level_sync` 跨域。

---

## 12. RX vs TX 数据通路对比

| 特性 | RX (接收) | TX (发送) |
|---|---|---|
| **数据方向** | GC080x → FPGA → DDR | DDR → FPGA → GC080x |
| **CDC方向** | BBP(61.44M) → SYS(250M) | SYS(250M) → BBP(61.44M) |
| **FIFO50数量** | 1个 (CH0+CH1合并后写入) | 2个 (CH0/CH1分开写入) |
| **FIFO50打包** | `{ensm_ctl[1:0], Q_tmp[13:0], I_tmp[15:0]}` | `{16'b0, Q[15:0], I[15:0]}` |
| **FIFO64** | 同步FIFO (SYS→SYS, 弹性缓冲) | 异步FIFO (SYS→BBP, 64→32宽度转换) |
| **CDC点总数** | 1个 (FIFO50) | 3个 (FIFO50×2 + FIFO64_32) |
| **LVDS I/O** | IDDR采样 (输入) | ODDR序列化 (输出) |
| **帧解析/组帧** | 根据RX_FRAME拆帧提取IQ | 根据read_cycle计数器组帧 |
| **通道标记** | Q[13]位标记CH0/CH1 | S_ch0_ch1_int分选写入不同FIFO |
| **IO方向控制** | IOTRIBUF t=1 (高阻输入) | IOTRIBUF t=0 (驱动输出) |
| **FB_CLK** | GC080x → DATA_CLK_P (输入) | FPGA ODDR → FB_CLK_P (输出) |

---

## 13. 完整时钟树 + 双向数据流总览

```
                                 I_BOARD_CLK (50M)
                                      │
                                   PLL SYS_CLK_U
                          ┌───────────┼───────────┐
                          │           │           │
                    O_SYS_CLK     S_FIR_CLK   S_DLY_CLK
                     (250M)       (200M)       (200M)
                          │                      │
              ┌───────────┴───────────┐      1ms定时器
              │                       │          │CDC
      Burst_Control1           FPGA_Reg_U        ↓
      (AXI HP Master)         (寄存器控制)   S_DATA_CLK_D0域
      ┌────┴─────┐
      │          │
  RX: WDATA   TX: RDATA
   ↑ 64-bit    ↓ 64-bit
   │             │
   │          FIFO64_32_U ──CDC──→ S_data_fifo_data2 (BBP域)
   │                                     ↓
   │     ┌───────────────────────────────┤
   │     │ FIFO50_U0/U1(TX) ──CDC──→ 数据源选择
   │     │   (SYS→BBP)                   ↓
   │     │                         Mode4 LVDS组帧
   │     │                               ↓
   │     │                    ODDR (12路DDR) + FRAME ODDR
   │     │                               ↓
   │     │                    ┌── O_TX_D[5:0]_P ──→ GC080x TX_DATA
   │     │                    ├── I_RX_D[5:0]_P ──→ (双向, TX时输出)
   │     │                    ├── O_TX_FRAME_P  ──→ GC080x TX_FRAME
   │     │                    └── O_FB_CLK_P    ──→ GC080x FB_CLK
   │     │
   │     │              I_DATA_CLK_P (61.44M)
   │     │                    │
   │     │              IDELAY → BUFG#1 → S_DATA_CLK (IDDR采样)
   │     │                                    │
   │     │                              BUFG#2 → S_DATA_CLK_D0
   │     │                              (BBP主时钟 61.44MHz)
   │     │                                    │
   │     │         ┌──────────────────────────┤
   │     │         │                          │
   │     │    ADC_Interface_U            DAC_Interface_U
   │     │    (RX数据通路)                (TX数据通路)
   │     │         │                          │
   │     │    IDDR采样                    ODDR输出
   │     │    帧解析 (FRAME)             组帧 (read_cycle)
   │     │    CH0/CH1提取                数据源MUX
   │     │    通道合并+打包              FIFO50×2 读出
   │     │         ↓                          ↑
   │     │    FIFO50(RX)                 FIFO50(TX)
   │     │    (BBP→SYS)                  (SYS→BBP)
   │     │         ↓                          ↑
   │     │    数据解包                    数据写入
   │     │    FIFO64组装                  (I_sys_clk域)
   │     │         ↓
   │     └─── FIFO64(RX,同步)
   │               ↓
   └──────── Burst_Control
                 (WDATA)
                   ↓
              AXI HP → DDR
```
