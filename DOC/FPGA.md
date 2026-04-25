# FPGA_TOP 数据流分析

## 1. 概述

本工程当前激活模式为 `CMOS_LVDS = 2`，对应 `LVDS_3489` 分支（安路 DR1 器件）。
LVDS 接口连接外部 ADC/DAC 芯片（AD9361/AD9371 类射频收发芯片），FPGA 作为 BBP（基带处理器）与射频芯片之间的桥梁。

---

## 2. 时钟结构

| 时钟信号 | 来源 | 用途 |
|---|---|---|
| `I_BOARD_CLK` | 外部板载晶振 | PLL 参考时钟 |
| `O_SYS_CLK` | `PLLF9F0D0P0_0`（SYS_CLK_U）输出 | 系统逻辑时钟 |
| `S_FIR_CLK` | 同上 PLL 输出 | FIR 滤波器时钟 |
| `S_DLY_CLK` | 同上 PLL 输出 | 延迟控制时钟 |
| `I_DATA_CLK_P` | 外部 ADC 提供的数据时钟（LVDS） | LVDS 接收采样时钟 |
| `S_DATA_CLK` | `DR1_LOGIC_BUFG` 缓冲后的 `I_DATA_CLK_P` | LVDS 接口本地时钟 |
| `S_DATA_CLK_D` | 与 `S_DATA_CLK` 直连（DR1 旁路 IDELAY） | 时钟延迟后版本 |
| `S_DATA_CLK_D0` | `DR1_LOGIC_BUFG` 全局缓冲后的 `S_DATA_CLK_D` | ADC/DAC 接口及 FIFO 工作时钟 |

---

## 3. LVDS RX 数据流（ADC 接收方向）

### 3.1 物理引脚输入

```
I_DATA_CLK_P  ──►  DR1_LOGIC_BUFG  ──►  S_DATA_CLK  ──►  S_DATA_CLK_D  ──►  S_DATA_CLK_D0
I_RX_FRAME_P  ──►  S_RX_FRAME
I_RX_D0_P ~ I_RX_D5_P  ──►  S_RX_D6 ~ S_RX_D11（高6路）
```

LVDS_3489 / ANLOGIC_DR1 模式下直接 assign（无 IBUFDS 差分缓冲器），仅使用 P 端：

```verilog
assign S_RX_D11 = I_RX_D5_P;
assign S_RX_D10 = I_RX_D4_P;
assign S_RX_D9  = I_RX_D3_P;
assign S_RX_D8  = I_RX_D2_P;
assign S_RX_D7  = I_RX_D1_P;
assign S_RX_D6  = I_RX_D0_P;
```

### 3.2 拼装并行数据总线

```verilog
assign S_RX_PDATA12 = {S_RX_D11, S_RX_D10, S_RX_D9, S_RX_D8,
                        S_RX_D7,  S_RX_D6,  S_RX_D5, S_RX_D4,
                        S_RX_D3,  S_RX_D2,  S_RX_D1, S_RX_D0};
assign S_RX_PFRAME  = S_RX_FRAME;
assign S_RX_PCLK    = S_DATA_CLK;
```

> 注：D0~D5 低 6 路来自 TX 端口（`O_TX_D0_P~O_TX_D5_P`）的回读，用于 P0/P1 双端口数据拼合。

### 3.3 ADC_Interface 模块

**例化名：** `ADC_Interface_U`

| 输入端口 | 连接信号 | 说明 |
|---|---|---|
| `I_P0_DATA` | `S_RX_PDATA12` | 12 位并行接收数据（P0 端口） |
| `I_P0_DATA_1` | `S_RX_PDATA12_1` | 12 位并行接收数据（P1 端口回读） |
| `I_RX_FRAME` | `S_RX_PFRAME` | 帧同步信号 |
| `I_bbp_clk` | `S_DATA_CLK_D0` | BBP 工作时钟 |

**输出端口（解帧后 IQ 数据）：**

| 输出端口 | 连接信号 | 说明 |
|---|---|---|
| `O_data_i` | `S_adc_data_i[15:0]` | ADC I 路数据 |
| `O_data_q` | `S_adc_data_q[15:0]` | ADC Q 路数据 |
| `O_data_en` | `S_adc_data_en` | IQ 数据有效使能 |
| `O_ch0_data_i/q` | `S_ch0_out_i/q` | 通道 0 IQ |
| `O_ch1_data_i/q` | `S_ch1_out_i/q` | 通道 1 IQ |
| `O_fifo64_read_data` | `S_fifo64_read_data` | 64 位打包数据输出至 DMA |
| `O_fifo64_data_count` | `S_fifo64_data_rx_count` | RX FIFO 水位 |

### 3.4 RX 数据去向（两条路径）

#### 路径 A：直通 DAC（环回）

```
S_adc_data_i/q  ──►  S_dac_data_i/q（assign 直连）  ──►  DAC_Interface_U.I_data_i/q
```

#### 路径 B：存入 ERAM / BRAM，再读出至上层

```
S_adc_data_i/q/en
  ──►  ERAM_Interface_U（ERAME_Interface）
       .I_adc_data_i/q/en
  存储后通过 O_dac_data_i/q/en  ──►  S_dac_data1_i/q/en  ──►  DAC_Interface_U.I_data1_i/q
```

#### 路径 C：LVDS 原始数据捕获（调试）

```
S_adc_dbg_iq_pack = {8'h00, S_adc_dbg_p0_data_q[11:0], S_adc_dbg_p0_data_i[11:0]}

S_adc_dbg_iq_pack  ──►  LVDS_RX_Capture_U（U_LVDS_RX_Capture）
                          时钟：S_DATA_CLK_D0
                          用途：通过寄存器接口抓取 LVDS 原始 IQ 数据，供调试读取
```

#### 路径 D：DMA 上传至 CPU DDR

```
S_fifo64_read_data / S_fifo64_read_data_en
  ──►  Burst_Control_U（Burst_Control1）
       .I_adc_data / .I_adc_data_en
  ──►  AXI4 Master（O_S00_AXI_*）  ──►  CPU DDR（HP0 端口）
```

---

## 4. LVDS TX 数据流（DAC 发送方向）

### 4.1 DAC_Interface 模块

**例化名：** `DAC_Interface_U`

DAC 数据有三个来源，通过 `I_source_sel`（`S_dac_source`）和 FIR bypass 控制选择：

| 来源 | 输入端口 | 信号 | 说明 |
|---|---|---|---|
| RX 直通/RX+FIR | `I_data_i/q` | `S_dac_data_i/q` 或 `S_data_out_i/q` | ADC 采样或滤波后数据 |
| TX BRAM/TX+FIR | `I_data1_i/q` | `S_dac_data1_i/q` 或 `S_dac_data2_i/q` | ERAM 读出或滤波后数据 |
| CPU DDR | `I_data2` | `S_dac_data3[63:0]` | DMA 从 DDR 下发的数据 |

**输出端口（并行数据总线）：**

| 输出端口 | 连接信号 | 说明 |
|---|---|---|
| `O_P1_DATA12` | `S_TX_PDATA12[11:0]` | 12 位 TX 并行数据（主路） |
| `O_P1_DATA12_1` | `S_TX_PDATA12_1[11:0]` | 12 位 TX 并行数据（副路） |
| `O_P1_DATA24` | `S_TX_PDATA24[23:0]` | 24 位 TX 合并数据（双端口模式） |
| `O_P1_FRAME` | `S_TX_PFRAME` | TX 帧同步 |
| `O_TX_CLK` | `S_FB_CLK` | TX 反馈时钟输出 |

### 4.2 物理引脚输出（LVDS_3489 / ANLOGIC_DR1）

```verilog
assign O_TX_D5_P = S_TX_PDATA12[5];
assign O_TX_D4_P = S_TX_PDATA12[4];
assign O_TX_D3_P = S_TX_PDATA12[3];
assign O_TX_D2_P = S_TX_PDATA12[2];
assign O_TX_D1_P = S_TX_PDATA12[1];
assign O_TX_D0_P = S_TX_PDATA12[0];

S_FB_CLK   ──►  S_FB_CLK（顶层输出端口，回送给射频芯片）
S_TX_PFRAME ──►  S_TX_PFRAME（顶层输出端口）
```

### 4.3 CPU DDR → DAC 路径（DMA 下行）

```
CPU  ──►  AXI4 Master（I_S00_AXI_*）
      ──►  Burst_Control_U
           .O_dac_data  ──►  S_dac_data3[63:0]
           .O_dac_data_en  ──►  S_dac_data3_en
      ──►  DAC_Interface_U.I_data2 / .I_data2_en
      ──►  S_TX_PDATA12  ──►  O_TX_D0_P ~ O_TX_D5_P（LVDS 输出）
```

---

## 5. 完整数据流总图（精细版）

### 5.1 RX 方向：LVDS → ADC → DDR

```
射频芯片（AD9361/AD9371）
  │
  ├─ I_DATA_CLK_P  ──► DR1_LOGIC_BUFG ──► S_DATA_CLK ──(assign旁路)──►
  │                                         S_DATA_CLK_D ──► DR1_LOGIC_BUFG ──► S_DATA_CLK_D0
  │                                                           （全局时钟，BBP/ADC/DAC接口时钟）
  │
  ├─ I_RX_FRAME_P  ──(assign)──► S_RX_FRAME ──► S_RX_PFRAME
  │
  └─ I_RX_D0_P~D5_P ──(assign)──► S_RX_D6~D11[11:6]  ◄── 高6路：ADC采样数据
       O_TX_D0_P~D5_P ──(assign)──► S_RX_D0~D5[5:0]   ◄── 低6路：TX引脚回读（P0端口复用）
                                        │
                                        ▼
                        S_RX_PDATA12[11:0] = {S_RX_D11,...,S_RX_D0}  （12位并行总线）
                                        │
          ┌─────────────────────────────┘
          │  ADC_Interface_U（bbp_clk 时钟域）
          │
          │  ① IDDR 解串（LVDS_3489+DR1 模式，仅高6位）
          │     I_P0_DATA[11:6] ──► DR1_LOGIC_IDDR ──► S_P0_DATA_P[11:6]（上升沿）
          │                                          └► S_P0_DATA_N[11:6]（下降沿）
          │     swap_port_sel 决定哪6位作为 S_DATA_P（I路）、S_DATA_N（Q路）
          │
          │  ② 移位积累12位 IQ（每拍拼入6位）
          │     S_P0_DATA_I[11:0] ← {S_P0_DATA_I[5:0], S_DATA_P[5:0]}  每 bbp_clk 移位
          │     S_P0_DATA_Q[11:0] ← {S_P0_DATA_Q[5:0], S_DATA_N[5:0]}
          │     经过 2 个时钟周期，12位完整 I/Q 数据就绪
          │
          │  ③ 帧同步解析（RX_FRAME 滑动寄存器）
          │     S_RX_FRAME[3:0] = {RX_FRAME_P_历史4拍}，根据 BBP_MODE 识别帧边沿
          │     帧到位时：将 S_P0_DATA_I/Q 写入 FIFO_50（带 frame 标志位）
          │
          │  写入格式（50 bit）：
          │     din[49:0] = {18'b0, ensm_pin[1:0], S_fifo_data_q_tmp[13:0], S_fifo_data_i_tmp[15:0]}
          │
          │  ─────────────────── 跨时钟域 FIFO ───────────────────────────────
          │  FIFO_50（DR1_SOFT_FIFO50）
          │     写时钟：I_bbp_clk       读时钟：I_sys_clk
          │  ────────────────────────────────────────────────────────────────
          │
          │  ④ sys_clk 域：FIFO_50 读出 → 重建 IQ
          │     S_data_i[15:0] = S_data_fifo_data[15:0]
          │     S_data_q[15:0] = {data[31:30], 1'b0, data[28:16]}
          │     S_data_en / S_data_ch0_ch1 ──► O_data_i/q/en（= S_adc_data_i/q/en）
          │                                        │
          │                          ┌─────────────┘
          │                          │  ⑤ 64位打包（sys_clk 域）
          │                          │     普通模式（每2拍触发）：
          │                          │       S_fifo64_write_data = {data_q, data_i, prev_q, prev_i}
          │                          │     BBP_MODE == 4'b110（每拍触发）：
          │                          │       S_fifo64_write_data = {data_qq, data_ii, data_q, data_i}
          │                          │
          │                          ▼
          │              FIFO_64（Soft_FIFO_64，sys_clk 同步 FIFO）
          │                 写：S_fifo64_write_en / S_fifo64_write_data
          │                 读：I_fifo64_read_en → O_fifo64_read_data[63:0]
          │                 水位：O_fifo64_data_count[10:0] → S_fifo64_data_rx_count
          │
          └──────────────────────────────────────────────────────────────────
                                        │
                          Burst_Control_U（sys_clk 时钟域）
                          ┌─────────────────────────────┐
                          │  触发条件：FIFO计数 >= 140   │
                          │  IDLE → WADDRESS → WDATA    │
                          │        → BRESP   → BEND     │
                          │                             │
                          │  O_adc_read_en              │
                          │  = S_w_handshake_d(打一拍)  │  ◄── 对齐 AXI W 握手
                          │  | S_adc_read_en(首拍预取)  │
                          │                             │
                          │  写数据：S_axi_wdata = I_adc_data（即64位IQ）
                          │  写地址：初始 S_HP0_Address_Base，每突发后递增
                          │           步长 = (burst_len+1)*8 + 8 字节
                          │  burst_len 由 FPGA_Reg 配置
                          └─────────────────────────────┘
                                        │ AXI4 写通道（HP0 端口）
                                        ▼
                              CPU DDR（O_S00_AXI_awaddr/wdata/wvalid/...）
```

---

### 5.2 TX 方向：DDR → DAC → LVDS

```
CPU DDR（AXI4 读通道 HP0）
  │
  │ I_S00_AXI_rdata[63:0]
  │         ▼
  │  Burst_Control_U（sys_clk）
  │  IDLE → RADDRESS → RDATA → BEND
  │  触发条件：DAC FIFO 剩余空间 > 1800
  │  S_axi_rdata → O_dac_data[63:0] → S_dac_data3[63:0]
  │
  │                              ┌── 路径A：ADC直通（环回）
  │                              │   S_adc_data_i/q ──assign──► S_dac_data_i/q
  │                              │
  │                              ├── 路径B：ERAM/BRAM 回放
  │                              │   ERAM_Interface_U → O_dac_data_i/q → S_dac_data1_i/q
  │                              │
  │  S_dac_data3 ────────────────┘
  │
  ▼
  DAC_Interface_U（bbp_clk / sys_clk 时钟域）
  ┌────────────────────────────────────────────────────────┐
  │  I_source_sel（S_dac_source）                         │
  │    0 → 使用 I_data_i/q（ADC直通/FIR）                 │
  │    1 → 使用 I_data2（CPU DDR DMA 数据）               │
  │  (I_data1_i/q 来自 ERAM/BRAM，另一路优先级)           │
  │                                                        │
  │  IQ → 帧封装（根据 BBP_MODE 选择帧格式）              │
  │  → TX FIFO 缓冲                                       │
  │                                                        │
  │  O_P1_DATA12[11:0]  ──► S_TX_PDATA12[11:0]           │
  │  O_P1_FRAME         ──► S_TX_PFRAME                   │
  │  O_TX_CLK           ──► S_FB_CLK                      │
  └────────────────────────────────────────────────────────┘
          │
          ▼  （LVDS_3489 + ANLOGIC_DR1 模式：直接 assign，无 OBUFDS）
  S_TX_PDATA12[5] ──► O_TX_D5_P
  S_TX_PDATA12[4] ──► O_TX_D4_P
  S_TX_PDATA12[3] ──► O_TX_D3_P
  S_TX_PDATA12[2] ──► O_TX_D2_P
  S_TX_PDATA12[1] ──► O_TX_D1_P
  S_TX_PDATA12[0] ──► O_TX_D0_P
  S_TX_PFRAME     ──► 射频芯片帧同步输入
  S_FB_CLK        ──► 射频芯片反馈时钟输入
          │
          ▼
  射频芯片 DAC（AD9361/AD9371）
```

---

### 5.3 时钟域汇总表

| 阶段 | 时钟 | 关键信号/模块 |
|---|---|---|
| LVDS 引脚采样 | `S_DATA_CLK_D0`（= bbp_clk）| DR1_LOGIC_IDDR、FRAME 移位寄存器 |
| IQ 帧解析、写 FIFO_50 | `I_bbp_clk`（= S_DATA_CLK_D0）| ADC_Interface 写端、S_capture_en |
| **跨时钟域** | FIFO_50 隔离 | bbp_clk → sys_clk |
| FIFO_50 读出、64位打包、FIFO_64 | `I_sys_clk`（= O_SYS_CLK）| ADC_Interface 读端、Soft_FIFO_64 |
| AXI4 DMA 突发读写 | `I_sys_clk` | Burst_Control1 状态机 |
| 寄存器配置 | `O_SYS_CLK` | FPGA_Reg_U、Avalon-MM |

---

### 5.4 调试旁路路径（LVDS 原始数据捕获）

```
S_adc_dbg_p0_data_i[11:0] ──┐
S_adc_dbg_p0_data_q[11:0] ──┤  打包  ──► S_adc_dbg_iq_pack[31:0]
                              │             = {8'h00, Q[11:0], I[11:0]}
                              │
                              ▼
              U_LVDS_RX_Capture（LVDS_RX_Capture）
                  时钟：S_DATA_CLK_D0
                  控制：FPGA_Reg_U 输出的 cap_rst_n/en/clr/rd_addr
                  输出：O_cap_data[31:0] → 通过 MM 总线读取（调试用）
```

---

## 6. 关键模块汇总

| 模块实例名 | 模块定义 | 功能 |
|---|---|---|
| `ADC_Interface_U` | `ADC_Interface` | LVDS 接收、IQ 解帧、FIFO 缓冲 |
| `DAC_Interface_U` | `DAC_Interface` | IQ 帧封装、LVDS 发送、FB_CLK 生成 |
| `ERAM_Interface_U` | `ERAME_Interface` | ADC 数据存储与 DAC 数据回放（片外 ERAM） |
| `BRAM_Interface_U` | `BRAM_Interface` | 同上（片内 BRAM，仅 BOARD_706_702=1 时使能） |
| `Burst_Control_U` | `Burst_Control1` | AXI4 DMA 控制，ADC 数据上传/DAC 数据下发 |
| `FPGA_Reg_U` | `FPGA_Reg` | 寄存器配置接口（Avalon-MM 总线） |
| `U_LVDS_RX_Capture` | `LVDS_RX_Capture` | LVDS 原始数据抓取（调试） |
| `SYS_CLK_U` | `PLLF9F0D0P0_0` | 系统时钟 PLL |

---

## 7. 注意事项

1. **ANLOGIC_DR1 宏**：当前工程定义了 `` `define ANLOGIC_DR1 1 ``，因此使用安路专用 `DR1_LOGIC_BUFG` 替代 Xilinx 的 `IBUFGDS`/`BUFG`/`IDELAYE2`，LVDS 时钟延迟被旁路（直连）。

2. **端口方向可换**：`swap_port_sel` 信号由 `FPGA_Reg_U` 控制，可以交换 P0/P1 端口的收发方向（`p0_dir_sel`/`p1_dir_sel`）。

3. **TDD 模式**：`O_TXNRX` 信号控制射频芯片收发切换，ADC_Interface 和 DAC_Interface 内部均有 TDD 时序计数器联动。

4. **FIR 滤波器**：`FILTER_TOP` 模块当前被注释掉（`/* ... */`），`S_rx_fir_bypsss`/`S_tx_fir_bypsss` 置 bypass 时 DAC 直接使用未滤波数据，`S_data_out_i/q` 及 `S_dac_data2_*` 在当前版本中不生效。

---

## 9. FIFO 寄存器控制详解

> **地址空间说明**：FPGA_Reg 接受两种基地址写法（兼容模式）：
> - 绝对地址：`0x8000_0000 + offset`
> - 相对地址：`0x0000_0000 + offset`
>
> 下表中 `offset` 均为 `addr[7:0]`，所属 `select0` 空间（`addr[11:8] == 4'h0`）。

---

### 9.1 FIFO 复位与使能控制

#### FIFO 复位寄存器（`0xAC`）

| 位域 | 信号 | 方向 | 复位值 | 说明 |
|---|---|---|---|---|
| bit[0] | `O_adc_fifo_reset` | W/R | 0 | **1 = FIFO 正常工作；0 = 复位 FIFO_50 和 FIFO_64** |

**关键自动行为**：当 Burst_Control1 完成一次完整 RX 写操作（`S_wr_once_finish` 上升沿），硬件会**自动将此位清零**（即触发一次复位），防止下次采集时 FIFO 带有残留数据。

**操作步骤**：
```
1. 写 0xAC = 0x00000000   // 先强制复位 FIFO（清空数据）
2. 等待 > 32 个 sys_clk   // 等待复位完成（内部计数器 32 拍）
3. 写 0xAC = 0x00000001   // 释放复位，FIFO 进入正常工作状态
```

---

### 9.2 FIFO_50（bbp_clk → sys_clk 跨时钟域）写控制

FIFO_50 的**写端完全由硬件自动驱动**，无直接写使能寄存器，但以下寄存器决定何时产生写使能脉冲：

#### BBP 帧格式寄存器（`0x3C`）

| 位域 | 信号 | 复位值（LVDS_3489） | 说明 |
|---|---|---|---|
| bit[3:0] | `O_BBP_MODE` | `4'b0011` | 决定 RX_FRAME 帧格式解析方式，从而决定何时触发 FIFO 写入 |

| BBP_MODE 值 | 对应帧格式 | 写入时机 |
|---|---|---|
| `4'b000` / `4'b001` | 单通道帧（FRAME 每拍一次） | RX_FRAME 下降沿时写入一次 IQ |
| `4'b010` | 双通道时分帧 | FRAME 0011 时写 CH0，FRAME 1100 时写 CH1 |
| `4'b011` / `4'b100` | LVDS 串行帧（当前默认） | 每帧完整6拍后写入 |
| `4'b110` | 并行4通道模式 | 每拍均触发写入（同时写 FIFO_64） |
| `4'b1001` | LVDS 2T2R 模式 | 双通道交替，FRAME 0011/1100 分别触发 |

#### ADC 通道选择寄存器（`0xA8`）

| 位域 | 信号 | 复位值 | 说明 |
|---|---|---|---|
| bit[1:0] | `O_adc_chan_sel` | `2'b11` | 选择采集通道：`00`=无效，`01`=CH0，`10`=CH1，`11`=双通道 |
| bit[5:4] | `O_dac_chan_sel` | `2'b11` | DAC 通道选择（同寄存器） |

---

### 9.3 FIFO_64（sys_clk 64-bit 打包）读控制

FIFO_64 的写端由 ADC_Interface 内部自动驱动（2拍 IQ → 1个64-bit word）。
**读端受 Burst_Control1 状态机控制，而 Burst_Control1 由以下寄存器启动：**

#### DMA 触发寄存器（`0xA0`）

| 位域 | 信号 | 复位值 | 说明 |
|---|---|---|---|
| bit[0] | `O_trig_restart[0]` | 0 | **1 = 触发 RX 方向（FIFO_64 → DDR）写突发** |
| bit[1] | `O_trig_restart[1]` | 0 | **1 = 触发 TX 方向（DDR → DAC FIFO）读突发** |
| bit[2] | `S_trig_restart_Mode` | 0 | **0 = 写完一次后自动清零（单次模式）；1 = 持续有效（连续模式）** |

**FIFO_64 读操作触发条件（同时满足）**：
1. `O_trig_restart[0] == 1`（已写 0xA0）
2. FIFO_64 中未读字数 `>= 140`（硬件内部检测，无需软件干预）

> `O_adc_read_en`（即 FIFO_64 读使能）由 Burst_Control1 内部 `S_w_handshake_d` 延迟对齐 AXI W 通道握手生成，**软件不可直接控制单次读使能**。

#### RX 连续采集控制寄存器（`0x10`）

| 位域 | 信号 | 复位值 | 说明 |
|---|---|---|---|
| bit[3] | `O_burst_rx_control` | 0 | **0 = 写满 `HP0_WR_LEN1` 后停止（单次）；1 = 循环连续写** |

---

### 9.4 DMA 地址与长度配置寄存器

| 偏移地址 | 信号 | 复位值 | 说明 |
|---|---|---|---|
| `0xF0` | `O_HP0_Address_Base` | 0 | **TX 方向 DDR 起始地址**（DAC 数据从此读）|
| `0xF4` | `O_HP0_Address_Base1` | 0 | **RX 方向 DDR 起始地址**（ADC 数据写到此处）|
| `0xF8` | `O_HP0_BURST_LEN[7:0]` | `0x0F` | **AXI 突发长度**：bit[3:0] = awlen/arlen（实际传输 `len+1` 拍）；bit[7:4] = awcache/arcache |
| `0x1C` | `O_HP0_WR_LEN[31:0]` | 4096 | **TX 方向总传输拍数**（AXI beat 数，实际字节数 = WR_LEN × 8）|
| `0xFC` | `O_HP0_WR_LEN1[31:0]` | 4096 | **RX 方向总传输拍数**（AXI beat 数，实际字节数 = WR_LEN1 × 8）|

> **地址步进规律**（Burst_Control1 内部）：
> 每完成一次突发后，地址自动递增 `(awlen + 1) * 8 + 8` 字节（含对齐补偿）。
> 当累计拍数达到 `WR_LEN/2`（代码中传入时右移1位），自动回绕到起始地址。

---

### 9.5 状态监控寄存器（只读）

| 偏移地址 | 说明 |
|---|---|
| `0xAC` | bit[0]：当前 `O_adc_fifo_reset` 值（1=正常，0=复位中）|
| `0xA0` | bit[1:0]：当前 `O_trig_restart` 值；bit[2]：`S_trig_restart_Mode` |
| `0xD8` | bit[8:0]：Burst_Control1 当前状态机状态（`I_burst_state`）；bit[31:16]：突发计数 |
| `0xE0` | bit[0]：`I_fifo64_overflow`（FIFO_64 写满溢出标志，高有效，需复位清除）|
| `0xE4` | `I_dataclk_1ms_cnt`：每 1ms bbp_clk 计数，用于校验 bbp 时钟频率 |

**Burst_Control1 状态机编码**：

| `I_burst_state[7:0]` | 状态名 | 含义 |
|---|---|---|
| `8'b00000001` | INIT | 等待触发 |
| `8'b00000010` | IDLE | 检查触发条件 |
| `8'b00000100` | WADDRESS | 发送 AXI 写地址（ADC→DDR）|
| `8'b00001000` | WDATA | 传输 FIFO_64 数据到 AXI W 通道 |
| `8'b00010000` | BRESP | 等待 AXI 写响应 |
| `8'b00100000` | RADDRESS | 发送 AXI 读地址（DDR→DAC）|
| `8'b01000000` | RDATA | 从 DDR 读取数据送 DAC FIFO |
| `8'b10000000` | BEND | 本次突发结束，准备下一次 |
| bit[8] | `S_wr_once_finish` | RX 写完整一帧标志（1 = 完成）|

---

### 9.6 DAC 数据源选择寄存器（`0x38`）

| 位域 | 信号 | 复位值 | 说明 |
|---|---|---|---|
| bit[2] | `O_dac_source` | 0 | **0 = ADC 直通 / ERAM 回放；1 = CPU DDR DMA 下行** |
| bit[1:0] | `O_CLK_EDGE_SEL` | 0 | TX 数据时钟边沿选择 |

---

### 9.7 完整操作流程

#### ▶ RX 采集一帧数据（LVDS → FIFO_50 → FIFO_64 → DDR）

```
Step 1: 配置 BBP 模式和通道
  写 0x3C = 0x00000003    // BBP_MODE = 4'b0011（LVDS_3489 默认帧格式）
  写 0xA8 = 0x00000003    // adc_chan_sel=11（双通道），dac_chan_sel=11

Step 2: 配置 DDR 目标地址和传输长度
  写 0xF4 = 0x10000000    // RX DDR 基地址（例：0x10000000）
  写 0xFC = 0x00001000    // RX 传输总长 = 4096 beat = 32768 字节
  写 0xF8 = 0x0000000F    // 突发长度 awlen=15（即16拍/次突发，每次128字节）

Step 3: 复位并使能 FIFO
  写 0xAC = 0x00000000    // 复位 FIFO_50 + FIFO_64
  （等待 ≥ 32 sys_clk 周期）
  写 0xAC = 0x00000001    // 释放复位，FIFO 开始接收数据
  （此时 ADC_Interface 开始自动写入 FIFO_50 → FIFO_64）

Step 4: 触发 DMA 写 DDR
  写 0x10 = 0x00000000    // burst_rx_control=0（单次，写满后停止）
  写 0xA0 = 0x00000001    // trig_restart[0]=1，触发 Burst_Control1 开始搬运

Step 5: 轮询等待完成
  循环读 0xD8，检查 bit[8]==1（S_wr_once_finish）
  或读 0xA0 等待 bit[0] 自动清零（需 S_trig_restart_Mode=0）

Step 6: 读取 DDR 中的 IQ 数据（CPU 侧 DMA 读取 0x10000000 起始的内存）
```

#### ▶ TX 回放一帧数据（DDR → DAC FIFO → LVDS）

```
Step 1: 配置 DAC 数据源
  写 0x38 = 0x00000004    // dac_source=1（使用 CPU DDR 数据）

Step 2: CPU 侧将 IQ 数据写入 DDR TX 缓冲区（例：0x20000000）

Step 3: 配置 DDR 源地址和传输长度
  写 0xF0 = 0x20000000    // TX DDR 基地址
  写 0x1C = 0x00001000    // TX 传输总长 = 4096 beat

Step 4: 触发 DMA 读 DDR → DAC
  写 0xA0 = 0x00000002    // trig_restart[1]=1，触发 DDR → DAC 传输
  或
  写 0xA0 = 0x00000003    // 同时触发 RX 和 TX（TDD 对齐场景）

Step 5: 轮询 0xD8 查看状态机是否回到 IDLE/INIT
```

#### ▶ 连续循环采集（RX 环形缓冲）

```
  写 0x10 = 0x00000008    // burst_rx_control=1（连续循环）
  写 0xA0 = 0x00000005    // trig_restart[0]=1，trig_restart_Mode=1（持续有效）
  // 此后 Burst_Control1 将在 FIFO_64 满足阈值时持续触发
  // CPU 通过读 DDR 环形区域获取数据，需自行管理读写指针
```

