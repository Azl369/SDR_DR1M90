/*
 * Copyright (c) 2023, Anlogic Inc. and Contributors. All rights reserved.
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include <stdio.h>
#include <math.h>
#include <time.h>
#include <stdint.h>
#include <errno.h>
#include "al_core.h"
#include "al_cache.h"
#include <stdlib.h>
#include "app_cmd.h"
#include "rx_dc_tracking_task.h"  // 添加 DC tracking 头文件
#include "custom_cfg.h"


/* FSM 状态定义（根据实际芯片手册确认）*/
#define FSM_STATE_WAIT      (0)
#define FSM_STATE_ALERT     (1)
#define FSM_STATE_TX        (2)
#define FSM_STATE_RX        (3)

/* RX ADC BRAM window:
 * Absolute address = 0x8010_0000 + 4*n
 * hal_fpga_read_reg() takes offset from FPGA_REG_BASE(0x8000_0000),
 * so use 0x0010_0000 here.
 */
#define ADC_RX_BRAM_OFFSET      (0x00100000U)
#define ADC_DUMP_WAIT_MS        (100U)
#define ADC_DUMP_SAMPLES        (1024U)
#define RX_DDR_DUMP_BEATS       (4096U)
#define RX_DDR_PREVIEW_BEATS    (4096U)
#define TX_DDR_PLAY_BEATS       (4096U)
#define TX_REPLAY_TIMES         (20U)

/* FPGA_Reg page0: HP0 RX DDR config */
#define HP0_ADDR_RX_OFF         (0xF4U)
#define HP0_ADDR_TX_OFF         (0xF0U)
#define HP0_BURST_LEN_OFF       (0xF8U)
#define HP0_WR_LEN_TX_OFF       (0x1CU)
#define HP0_WR_LEN1_OFF         (0xFCU)
#define BURST_TRIG_CTRL_OFF     (0xA0U)
#define ADC_FIFO_RESET_OFF      (0xACU)
#define BURST_STATE_OFF         (0xD8U)
#define DAC_CTRL_OFF            (0x34U)
#define DAC_SOURCE_OFF          (0x38U)

#define RX_DDR_BURST_LEN_CFG    (0x0FU)
#define RX_DDR_DONE_TIMEOUT_MS  (500U)

// #define ADC_DUMP_FILE_NAME      "adc_iq_dump.txt"

/* Direct LVDS capture registers (FPGA_Reg page0) */
#define LVDS_CAP_CTRL_OFF       (0x24U) /* bit0 rst_n, bit1 en, bit2 clr(pulse) */
#define LVDS_CAP_STATUS_OFF     (0x28U) /* read status / write rd_addr[11:0] */
#define LVDS_CAP_RD_ADDR_OFF    (0xBCU)
#define LVDS_CAP_DATA_OFF       (0xCCU)

/* FPGA_Reg address_select1 space ([11:8]=0x2) */
#define SWAP_PORT_SEL_OFF       (0x2C0U)
#define TDD_FDD_P0P1_OFF        (0x22CU)

#define LVDS_CAP_POINTS         (4096U)
#define LVDS_CAP_DONE_MASK      (1U << 0)
#define LVDS_CAP_OVF_MASK       (1U << 1)
#define LVDS_CAP_FRAME_LOCK_MASK (1U << 8)
#define LVDS_CAP_FRAME_HIST_SHIFT (9U)
#define LVDS_CAP_FRAME_HIST_MASK  (0xFU << LVDS_CAP_FRAME_HIST_SHIFT)

/* RX self tone source selection before LVDS capture:
 * 1 -> RX1 (0x070=0x80, 0x074=0x03)
 * 2 -> RX2 (0x070=0x40, 0x075=0x03)
 */
#define RX_SELF_TONE_CH         (1U)

__attribute__((used, section(".noncacheable"), aligned(64)))
volatile unsigned int g_lvds_rx_pdata12_dump[LVDS_CAP_POINTS];

__attribute__((used, section(".noncacheable"), aligned(64)))
volatile unsigned int g_lvds_rx_pdata12_meta[8];

__attribute__((used, section(".noncacheable"), aligned(64)))
volatile unsigned int g_lvds_rx_iq24_dump[LVDS_CAP_POINTS];

/* RX DDR dump helper buffers for OpenOCD/GDB:
 * g_rx_ddr_meta layout:
 * [0] tag 'RXDD'
 * [1] base addr from reg 0xF4
 * [2] wr_len1  from reg 0xFC
 * [3] burst_len from reg 0xF8
 * [4] max_beats = wr_len1 >> 1
 * [5] preview_beats
 * [6] preview_bytes
 * [7] low32(g_rx_ddr_preview addr)
 * [8] high32(g_rx_ddr_preview addr)
 */
__attribute__((used, section(".noncacheable"), aligned(64)))
volatile unsigned int g_rx_ddr_meta[16];

__attribute__((used, section(".noncacheable"), aligned(64)))
volatile uint64_t g_rx_ddr_preview[RX_DDR_PREVIEW_BEATS];

static void lvds_cap_set_ctrl(unsigned int rst_n, unsigned int en, unsigned int clr)
{
    unsigned int v;
    v = ((rst_n & 0x1U) << 0) | ((en & 0x1U) << 1) | ((clr & 0x1U) << 2);
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], LVDS_CAP_CTRL_OFF, v);
}

static void cfg_rx_self_tone(unsigned int rx_ch)
{
    if (rx_ch == 1U)
    {
        hal_spi_write_reg(&g_phy_obj[g_phy_select], 0x070, 0x80);
        hal_spi_write_reg(&g_phy_obj[g_phy_select], 0x074, 0x03);
        LOG_MAIN("RX self tone enabled on RX1: [0x070]=0x80, [0x074]=0x03\n");
    }
    else if (rx_ch == 2U)
    {
        hal_spi_write_reg(&g_phy_obj[g_phy_select], 0x070, 0x40);
        hal_spi_write_reg(&g_phy_obj[g_phy_select], 0x075, 0x03);
        LOG_MAIN("RX self tone enabled on RX2: [0x070]=0x40, [0x075]=0x03\n");
    }
    else
    {
        LOG_MAIN("RX self tone skip: invalid channel %u\n", rx_ch);
    }

    unsigned int v070 = hal_spi_read_reg(&g_phy_obj[g_phy_select], 0x070);
    unsigned int v074 = hal_spi_read_reg(&g_phy_obj[g_phy_select], 0x074);
    LOG_MAIN("Self-tone verify: [0x070]=0x%02X (expect 0x80), [0x074]=0x%02X (expect 0x03)\n",
             v070, v074);
}

static int lvds_capture_auto_4096(void)
{
    unsigned int i;
    unsigned int status;
    unsigned int status_lock;
    unsigned int timeout;
    unsigned int frame_hist;
    unsigned int bbp_mode;
    unsigned int adc_sel;
    unsigned int swap_sel;

    /* For current board wiring in mode9 capture, prefer low-6bit group. */
    bbp_mode = hal_fpga_read_reg(&g_phy_obj[g_phy_select], 0x3CU) & 0xFU;
    adc_sel = hal_fpga_read_reg(&g_phy_obj[g_phy_select], 0xA8U) & 0x3U;
    if (bbp_mode == 9U) {
        hal_fpga_write_reg(&g_phy_obj[g_phy_select], SWAP_PORT_SEL_OFF, 0x1U);
        CHIP_DELAY(1);
        swap_sel = hal_fpga_read_reg(&g_phy_obj[g_phy_select], SWAP_PORT_SEL_OFF) & 0x1U;
        LOG_MAIN("LVDS CAP prep: mode=%u adc_chan_sel=%u force swap_port_sel=%u\n",
                 bbp_mode, adc_sel, swap_sel);
    }

    /* 1) hold reset */
    lvds_cap_set_ctrl(0U, 0U, 0U);
    CHIP_DELAY(1);

    /* 2) release reset + clear pulse */
    lvds_cap_set_ctrl(1U, 0U, 1U);
    CHIP_DELAY(1);
    lvds_cap_set_ctrl(1U, 0U, 0U);

    /* 3) start capture */
    lvds_cap_set_ctrl(1U, 1U, 0U);

    /* 4) wait frame lock first (mode9 frame-aligned capture) */
    timeout = 200U;
    status_lock = 0U;
    do {
        status = hal_fpga_read_reg(&g_phy_obj[g_phy_select], LVDS_CAP_STATUS_OFF);
        status_lock = status;
        if (status & LVDS_CAP_FRAME_LOCK_MASK) {
            break;
        }
        CHIP_DELAY(1);
    } while (--timeout);

    if (timeout == 0U) {
        frame_hist = (status_lock & LVDS_CAP_FRAME_HIST_MASK) >> LVDS_CAP_FRAME_HIST_SHIFT;
        lvds_cap_set_ctrl(1U, 0U, 0U);
        LOG_MAIN("LVDS CAP frame-lock timeout, status=0x%08X frame_hist=0x%X\n", status_lock, frame_hist);
        return -1;
    }

    /* 5) wait done after lock */
    timeout = 300U;
    do {
        status = hal_fpga_read_reg(&g_phy_obj[g_phy_select], LVDS_CAP_STATUS_OFF);
        if (status & LVDS_CAP_DONE_MASK) {
            break;
        }
        CHIP_DELAY(1);
    } while (--timeout);

    /* 6) stop capture */
    lvds_cap_set_ctrl(1U, 0U, 0U);

    if (timeout == 0U) {
        frame_hist = (status & LVDS_CAP_FRAME_HIST_MASK) >> LVDS_CAP_FRAME_HIST_SHIFT;
        LOG_MAIN("LVDS CAP done-timeout, status=0x%08X lock=%u frame_hist=0x%X\n",
                 status,
                 (unsigned int)((status & LVDS_CAP_FRAME_LOCK_MASK) ? 1U : 0U),
                 frame_hist);
        return -1;
    }

    /* 7) read out 4096 points */
    for (i = 0; i < LVDS_CAP_POINTS; i++) {
        unsigned int raw;

        hal_fpga_write_reg(&g_phy_obj[g_phy_select], LVDS_CAP_STATUS_OFF, i);
        raw = hal_fpga_read_reg(&g_phy_obj[g_phy_select], LVDS_CAP_DATA_OFF);
        g_lvds_rx_pdata12_dump[i] = raw;           /* keep raw 32-bit readback */

        /* packed format from FPGA: {8'h00, Q[11:0], I[11:0]} */
        g_lvds_rx_iq24_dump[i] = (raw & 0x00FFFFFFU); /* no sign extension */
    }

    g_lvds_rx_pdata12_meta[0] = 0x4C564453U; /* 'LVDS' */
    g_lvds_rx_pdata12_meta[1] = LVDS_CAP_POINTS;
    g_lvds_rx_pdata12_meta[2] = status;
    g_lvds_rx_pdata12_meta[3] = hal_fpga_read_reg(&g_phy_obj[g_phy_select], LVDS_CAP_RD_ADDR_OFF);
    g_lvds_rx_pdata12_meta[4] = ((status & LVDS_CAP_OVF_MASK) ? 1U : 0U) |
                                ((status & LVDS_CAP_FRAME_LOCK_MASK) ? (1U << 1) : 0U) |
                                (((status & LVDS_CAP_FRAME_HIST_MASK) >> LVDS_CAP_FRAME_HIST_SHIFT) << 8);
    g_lvds_rx_pdata12_meta[5] = g_lvds_rx_pdata12_dump[0];
    g_lvds_rx_pdata12_meta[6] = g_lvds_rx_pdata12_dump[LVDS_CAP_POINTS - 1U];
    g_lvds_rx_pdata12_meta[7] = 0x5A5AA5A5U;

    frame_hist = (status & LVDS_CAP_FRAME_HIST_MASK) >> LVDS_CAP_FRAME_HIST_SHIFT;
    LOG_MAIN("LVDS CAP done. status=0x%08X ovf=%u lock=%u frame_hist=0x%X\n",
             status,
             (unsigned int)((status & LVDS_CAP_OVF_MASK) ? 1U : 0U),
             (unsigned int)((status & LVDS_CAP_FRAME_LOCK_MASK) ? 1U : 0U),
             frame_hist);
    LOG_MAIN("g_lvds_rx_pdata12_dump @ 0x%llX, bytes=0x%X\n",
             (unsigned long long)(uintptr_t)g_lvds_rx_pdata12_dump,
             (unsigned int)sizeof(g_lvds_rx_pdata12_dump));
    LOG_MAIN("g_lvds_rx_iq24_dump @ 0x%llX, bytes=0x%X (Q[23:12], I[11:0])\n",
             (unsigned long long)(uintptr_t)g_lvds_rx_iq24_dump,
             (unsigned int)sizeof(g_lvds_rx_iq24_dump));
    LOG_MAIN("g_lvds_rx_pdata12_meta @ 0x%llX, bytes=0x%X\n",
             (unsigned long long)(uintptr_t)g_lvds_rx_pdata12_meta,
             (unsigned int)sizeof(g_lvds_rx_pdata12_meta));

    return 0;
}


/* 读取 FSM 状态寄存器 */
static unsigned char get_fsm_state(void)
{
    unsigned char state;
    state = hal_spi_read_reg(&g_phy_obj[g_phy_select], 0x0da);
    return state & 0x03;  /* 取低 2 位 */
}

/* 打印 FSM 状态 */
static void print_fsm_state(const char *tag)
{
    unsigned char state;
    state = get_fsm_state();

    switch (state)
    {
        case FSM_STATE_WAIT:
            LOG_MAIN("[%s] FSM State: WAIT (0x%02X)\n", tag, state);
            break;
        case FSM_STATE_ALERT:
            LOG_MAIN("[%s] FSM State: ALERT (0x%02X)\n", tag, state);
            break;
        case FSM_STATE_RX:
            LOG_MAIN("[%s] FSM State: RX (0x%02X)\n", tag, state);
            break;
        case FSM_STATE_TX:
            LOG_MAIN("[%s] FSM State: TX (0x%02X)\n", tag, state);
            break;
        default:
            LOG_MAIN("[%s] FSM State: UNKNOWN (0x%02X)\n", tag, state);
            break;
    }
}

static void dump_adc_bram_samples(unsigned int start_word, unsigned int words)
{
    unsigned int i;

    LOG_MAIN("Wait %u ms before reading ADC BRAM...\n", ADC_DUMP_WAIT_MS);
    CHIP_DELAY(ADC_DUMP_WAIT_MS);

    LOG_MAIN("Dump ADC BRAM: offset=0x%08X, start_word=%u, words=%u\n",
             ADC_RX_BRAM_OFFSET, start_word, words);

    for (i = 0; i < words; i++)
    {
        unsigned int reg_off = ADC_RX_BRAM_OFFSET + ((start_word + i) << 2);
        unsigned int raw = hal_fpga_read_reg(&g_phy_obj[g_phy_select], reg_off);
        short i_data = (short)(raw & 0xFFFFU);
        short q_data = (short)((raw >> 16) & 0xFFFFU);

        LOG_MAIN("ADC[%04u] RAW=0x%08X I=%6d Q=%6d\n",
                 start_word + i, raw, i_data, q_data);
    }
}

static void dump_fpga_rx_path_regs(void)
{
    unsigned int r08;
    unsigned int r34;
    unsigned int r3c;
    unsigned int ra0;
    unsigned int ra8;
    unsigned int rac;
    unsigned int rb0;
    unsigned int rc0;
    unsigned int r2c0;
    unsigned int r22c;

    r08 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], 0x08);
    r34 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], 0x34);
    r3c = hal_fpga_read_reg(&g_phy_obj[g_phy_select], 0x3C);
    ra0 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], 0xA0);
    ra8 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], 0xA8);
    rac = hal_fpga_read_reg(&g_phy_obj[g_phy_select], 0xAC);
    rb0 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], 0xB0);
    rc0 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], 0xC0);
    r2c0 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], SWAP_PORT_SEL_OFF);
    r22c = hal_fpga_read_reg(&g_phy_obj[g_phy_select], TDD_FDD_P0P1_OFF);
    unsigned int rd8 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], 0xD8);

    LOG_MAIN("===== FPGA RX PATH REG DUMP =====\n");
    LOG_MAIN("R[0x08]=0x%08X (bit0 RESETB_AD, bit1 RESETB_FPGA, bit2 RESETB_QEC)\n", r08);
    LOG_MAIN("R[0x34]=0x%08X (dac/rxdata2txbuff/clock control)\n", r34);
    LOG_MAIN("R[0x3C]=0x%08X (BBP_MODE=%u)\n", r3c, (unsigned int)(r3c & 0xF));
    LOG_MAIN("R[0xA0]=0x%08X (trig_restart_mode=%u, trig_restart=%u)\n",
             ra0, (unsigned int)((ra0 >> 2) & 0x1), (unsigned int)(ra0 & 0x3));
    LOG_MAIN("R[0xA8]=0x%08X (adc_chan_sel=%u, dac_chan_sel=%u)\n",
             ra8, (unsigned int)(ra8 & 0x3), (unsigned int)((ra8 >> 4) & 0x3));
    LOG_MAIN("R[0xAC]=0x%08X (adc_fifo_reset=%u)\n", rac, (unsigned int)(rac & 0x1));
    LOG_MAIN("R[0xB0]=0x%08X (TDD_Control=%u)\n", rb0, (unsigned int)(rb0 & 0x3));
    LOG_MAIN("R[0xC0]=0x%08X (RX1_DATA_SEL=%u, RX2_DATA_SEL=%u)\n",
             rc0, (unsigned int)(rc0 & 0x7), (unsigned int)((rc0 >> 4) & 0x7));
    LOG_MAIN("R[0x2C0]=0x%08X (swap_port_sel=%u)\n", r2c0, (unsigned int)(r2c0 & 0x1));
    LOG_MAIN("R[0x22C]=0x%08X (TDD_FDD_p0p1=%u%u)\n",
             r22c,
             (unsigned int)((r22c >> 1) & 1),
             (unsigned int)(r22c & 1));
    LOG_MAIN("R[0xD8]=0x%08X (burst_state[8:0]=0x%03X)\n", rd8, rd8 & 0x1FF);
    LOG_MAIN("=================================\n");
}

static void pulse_fpga_trig_restart(void)
{
    /* ERAME RX write path requires trig_restart to arm write window. */
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], 0xA0, 0x1);
    CHIP_DELAY(1);
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], 0xA0, 0x0);
}

static int start_ddr_to_dac_playback(unsigned int base_addr, unsigned int beats)
{
    unsigned int wr_len_cfg;
    unsigned int r34;
    unsigned int r38;
    unsigned int r_a0;
    unsigned int r_f0;
    unsigned int r_f8;
    unsigned int r_1c;

    if ((base_addr & 0x7U) != 0U)
    {
        LOG_MAIN("TX DDR base align error: 0x%08X\n", base_addr);
        return -1;
    }

    if (beats == 0U)
        beats = TX_DDR_PLAY_BEATS;

    wr_len_cfg = beats * 2U; /* Burst_Control1 uses {1'b0,WR_LEN[31:1]} as 64-bit beats */

    /* 1) configure DAC path: source=CPU_DDR, dac_control[1:0]=2'b11 (TX BRAM/DDRx path), dac_control[2]=0 */
    r38 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], DAC_SOURCE_OFF);
    r34 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], DAC_CTRL_OFF);
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], DAC_SOURCE_OFF, (r38 | 0x4U));
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], DAC_CTRL_OFF, ((r34 & ~0x7U) | 0x3U));

    /* 2) configure HP0 TX DDR read window */
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], HP0_ADDR_TX_OFF, base_addr);
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], HP0_BURST_LEN_OFF, RX_DDR_BURST_LEN_CFG);
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], HP0_WR_LEN_TX_OFF, wr_len_cfg);

    /* 3) start TX DDR->DAC path: trig_restart[1]=1 (level hold) */
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], BURST_TRIG_CTRL_OFF, 0x0U);
    CHIP_DELAY(1);
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], BURST_TRIG_CTRL_OFF, 0x2U);
    CHIP_DELAY(1);

    r_f0 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], HP0_ADDR_TX_OFF);
    r_f8 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], HP0_BURST_LEN_OFF);
    r_1c = hal_fpga_read_reg(&g_phy_obj[g_phy_select], HP0_WR_LEN_TX_OFF);
    r_a0 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], BURST_TRIG_CTRL_OFF);

    LOG_MAIN("DDR->DAC start: F0(base)=0x%08X F8(burst)=0x%02X 1C(wr_len)=0x%08X A0=0x%08X\n",
             r_f0, (r_f8 & 0xFFU), r_1c, r_a0);
    return 0;
}

static int start_fifo64_to_ddr_capture(void)
{
    unsigned int timeout;
    unsigned int state;
    unsigned int base_addr_cfg;
    unsigned int wr_len1_cfg;

    /* Route HP0 RX write target to a known noncacheable DDR buffer. */
    base_addr_cfg = (unsigned int)((uintptr_t)g_rx_ddr_preview & 0xFFFFFFFFULL);
    wr_len1_cfg = RX_DDR_PREVIEW_BEATS * 2U; /* beats = WR_LEN1 >> 1 */

    /* 1) clear FIFO64 first, then release reset */
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], ADC_FIFO_RESET_OFF, 0x0U);
    CHIP_DELAY(1);
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], ADC_FIFO_RESET_OFF, 0x1U);
    CHIP_DELAY(1);

    /* 2) configure HP0 RX write window */
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], HP0_ADDR_RX_OFF, base_addr_cfg);
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], HP0_BURST_LEN_OFF, RX_DDR_BURST_LEN_CFG);
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], HP0_WR_LEN1_OFF, wr_len1_cfg);

    /* 3) restart RX->DDR path cleanly */
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], BURST_TRIG_CTRL_OFF, 0x0U);
    CHIP_DELAY(1);
    /* bit0=1, mode(bit2)=0 (level hold) */
    hal_fpga_write_reg(&g_phy_obj[g_phy_select], BURST_TRIG_CTRL_OFF, 0x1U);

    /* 4) wait one-shot done flag (I_burst_state[8] exposed in reg 0xD8 bit8) */
    timeout = RX_DDR_DONE_TIMEOUT_MS;
    do {
        state = hal_fpga_read_reg(&g_phy_obj[g_phy_select], BURST_STATE_OFF);
        if (state & (1U << 8))
            break;
        CHIP_DELAY(1);
    } while (--timeout);

    if (timeout == 0U) {
        LOG_MAIN("RX->DDR start timeout: D8=0x%08X\n", state);
        return -1;
    }

    LOG_MAIN("RX->DDR started: F4(base)=0x%08X F8(burst)=0x%02X FC(wr_len1)=0x%08X D8=0x%08X\n",
             base_addr_cfg, RX_DDR_BURST_LEN_CFG, wr_len1_cfg, state);
    return 0;
}

static void dump_rx_ddr_samples(unsigned int start_beat, unsigned int beats)
{
    unsigned int i;
    unsigned int base_addr;
    unsigned int burst_len;
    unsigned int wr_len1;
    unsigned int max_beats;
    unsigned int preview_beats;
    uintptr_t start_addr;
    uintptr_t end_addr;
    volatile uint64_t *p64;

    if (beats == 0U)
        return;

    base_addr = hal_fpga_read_reg(&g_phy_obj[g_phy_select], HP0_ADDR_RX_OFF);
    burst_len = hal_fpga_read_reg(&g_phy_obj[g_phy_select], HP0_BURST_LEN_OFF);
    wr_len1 = hal_fpga_read_reg(&g_phy_obj[g_phy_select], HP0_WR_LEN1_OFF);
    max_beats = (wr_len1 >> 1); /* RTL uses {1'b0, WR_LEN1[31:1]} for RX beat count */

    if ((base_addr & 0x7U) != 0U)
    {
        LOG_MAIN("RX DDR base is not 8-byte aligned: 0x%08X\n", base_addr);
        return;
    }

    if (base_addr == 0U)
    {
        LOG_MAIN("RX DDR base is 0x00000000, skip dump. Please set FPGA reg 0xF4 first.\n");
        return;
    }

    if ((max_beats != 0U) && (start_beat >= max_beats))
    {
        LOG_MAIN("start_beat out of range: start=%u max=%u (from WR_LEN1=0x%08X)\n",
                 start_beat, max_beats, wr_len1);
        return;
    }

    if ((max_beats != 0U) && ((start_beat + beats) > max_beats))
        beats = max_beats - start_beat;

    start_addr = (uintptr_t)base_addr + ((uintptr_t)start_beat << 3);
    end_addr = start_addr + ((uintptr_t)beats << 3);

    AlCache_InvalidateDcacheRange((AL_UINTPTR)start_addr, (AL_UINTPTR)end_addr);
    p64 = (volatile uint64_t *)start_addr;

    preview_beats = beats;
    if (preview_beats > RX_DDR_PREVIEW_BEATS)
        preview_beats = RX_DDR_PREVIEW_BEATS;
    for (i = 0; i < preview_beats; i++)
        g_rx_ddr_preview[i] = p64[i];

    g_rx_ddr_meta[0] = 0x52584444U; /* 'RXDD' */
    g_rx_ddr_meta[1] = base_addr;
    g_rx_ddr_meta[2] = wr_len1;
    g_rx_ddr_meta[3] = burst_len;
    g_rx_ddr_meta[4] = max_beats;
    g_rx_ddr_meta[5] = preview_beats;
    g_rx_ddr_meta[6] = preview_beats * 8U;
    g_rx_ddr_meta[7] = (unsigned int)((uintptr_t)g_rx_ddr_preview & 0xFFFFFFFFULL);
    g_rx_ddr_meta[8] = (unsigned int)(((uintptr_t)g_rx_ddr_preview >> 32) & 0xFFFFFFFFULL);

    LOG_MAIN("RX DDR dump: base=0x%08X WR_LEN1=0x%08X burst=0x%08X max_beats=%u start=%u beats=%u\n",
             base_addr, wr_len1, burst_len, max_beats, start_beat, beats);
    LOG_MAIN("OpenOCD dump command example:\n");
    LOG_MAIN("  dump_image rx_ddr.bin 0x%08X 0x%08X\n", base_addr, max_beats * 8U);
    LOG_MAIN("Preview buffer @0x%llX bytes=0x%X (g_rx_ddr_preview), meta @0x%llX (g_rx_ddr_meta)\n",
             (unsigned long long)(uintptr_t)g_rx_ddr_preview, (unsigned int)(preview_beats * 8U),
             (unsigned long long)(uintptr_t)g_rx_ddr_meta);
    LOG_MAIN("64-bit word bit map: [15:0]=I0, [31:16]=Q0, [47:32]=I1, [63:48]=Q1\n");
    LOG_MAIN("LVDS valid bits are low12: I0[11:0], Q0[27:16][11:0], I1[43:32][11:0], Q1[59:48][11:0]\n");
    LOG_MAIN("Note: Q channel in RTL has one forced 0 bit at [29]/[61] due to {q[15:14],1'b0,q[12:0]} packing.\n");

    for (i = 0; i < beats; i++)
    {
        uint64_t raw = p64[i];
        unsigned int i0_u12 = (unsigned int)(raw & 0xFFFULL);
        unsigned int q0_u12 = (unsigned int)((raw >> 16) & 0xFFFULL);
        unsigned int i1_u12 = (unsigned int)((raw >> 32) & 0xFFFULL);
        unsigned int q1_u12 = (unsigned int)((raw >> 48) & 0xFFFULL);
        int i0_s12 = (i0_u12 & 0x800U) ? (int)(i0_u12 | 0xFFFFF000U) : (int)i0_u12;
        int q0_s12 = (q0_u12 & 0x800U) ? (int)(q0_u12 | 0xFFFFF000U) : (int)q0_u12;
        int i1_s12 = (i1_u12 & 0x800U) ? (int)(i1_u12 | 0xFFFFF000U) : (int)i1_u12;
        int q1_s12 = (q1_u12 & 0x800U) ? (int)(q1_u12 | 0xFFFFF000U) : (int)q1_u12;
        unsigned int lo = (unsigned int)(raw & 0xFFFFFFFFULL);
        unsigned int hi = (unsigned int)((raw >> 32) & 0xFFFFFFFFULL);

        if (i < 32)
            LOG_MAIN("DDR_RX[%04u] RAW=0x%016llX | IQ0=(%6d,%6d) IQ1=(%6d,%6d)\n",
                     start_beat + i,
                     (unsigned long long)raw,
                     i0_s12, q0_s12, i1_s12, q1_s12);
    }
}

static int dump_adc_bram_to_file(const char *file_name, unsigned int start_word, unsigned int words)
{
#if 1
    unsigned int i;
    FILE *fp;
    const char *used_path = NULL;
    const char *fallback_paths[] = {
        file_name,
        "./adc_iq_dump.txt",
        "adc_iq_dump.txt",
        "C:/temp/adc_iq_dump.txt",
        "0:/adc_iq_dump.txt"
    };
    unsigned int p;

    LOG_MAIN("Wait %u ms before dumping ADC BRAM to file...\n", ADC_DUMP_WAIT_MS);
    CHIP_DELAY(ADC_DUMP_WAIT_MS);

    fp = NULL;
    errno = 0;
    for (p = 0; p < (sizeof(fallback_paths) / sizeof(fallback_paths[0])); p++)
    {
        if (fallback_paths[p] == NULL || fallback_paths[p][0] == '\0')
            continue;

        fp = fopen(fallback_paths[p], "w");
        if (fp != NULL)
        {
            used_path = fallback_paths[p];
            break;
        }
    }

    if (fp == NULL)
    {
        LOG_MAIN("open file failed: %s, errno=%d\n", file_name, errno);
        return -1;
    }

    fprintf(fp, "# index raw_hex i_data q_data\n");
    for (i = 0; i < words; i++)
    {
        unsigned int reg_off = ADC_RX_BRAM_OFFSET + ((start_word + i) << 2);
        unsigned int raw = hal_fpga_read_reg(&g_phy_obj[g_phy_select], reg_off);
        short i_data = (short)(raw & 0xFFFFU);
        short q_data = (short)((raw >> 16) & 0xFFFFU);

        fprintf(fp, "%u 0x%08X %d %d\n", start_word + i, raw, i_data, q_data);
    }

    fclose(fp);
    LOG_MAIN("ADC IQ dump done: %s, words=%u\n", used_path, words);
    return 0;
#else
    (void)file_name;
    (void)start_word;
    (void)words;
    LOG_MAIN("HAVE_FS is disabled, cannot dump ADC IQ to file.\n");
    return -1;
#endif
}


AL_S32 main()
{
    int argc = 1;
    char *argv[] = {"gc080x_daemon"};
    int t_cnt;
    int ret;

    ret = test_main(argc, argv);
    if (ret < 0)
    {
        LOG_MAIN("chip init failed!\n");
        return -1;
    }

    //lvds tunning best result
    hal_spi_write_reg(&g_phy_obj[g_phy_select], 0x6a, 0x40); 

    /*  配置 RX DC tracking 参数（通道 0） */
    // g_phy_obj[g_phy_select].rxdc_track_thread[0].hold_cnt = 0;
    // g_phy_obj[g_phy_select].rxdc_track_thread[0].track_cnt = 0;
    // g_phy_obj[g_phy_select].rxdc_track_thread[0].debug = 0;
    // g_phy_obj[g_phy_select].rxdc_track_thread[0].tia = 1;
    // g_phy_obj[g_phy_select].rxdc_track_thread[0].thread.need_exit = 0;

    // /* 执行 DC tracking 循环 */
    // LOG_MAIN("Start RX DC tracking (CH0)...\n");
    // for (t_cnt = 0; t_cnt < 200; t_cnt++)
    // {
    //     rx1_dc_tracking_task(&g_phy_obj[g_phy_select]);

    //     // 1ms
    //     CHIP_DELAY(1);


    //     if (t_cnt % 50 == 0)
    //     {
    //         LOG_MAIN("DC tracking progress: %d/200\n", t_cnt);
    //     }
    // }
    // LOG_MAIN("RX DC tracking (CH0) completed.\n");

    // /*chan1 DC tracking */
    // g_phy_obj[g_phy_select].rxdc_track_thread[1].hold_cnt = 0;
    // g_phy_obj[g_phy_select].rxdc_track_thread[1].track_cnt = 0;
    // g_phy_obj[g_phy_select].rxdc_track_thread[1].debug = 0;
    // g_phy_obj[g_phy_select].rxdc_track_thread[1].tia = 1;
    // g_phy_obj[g_phy_select].rxdc_track_thread[1].thread.need_exit = 0;

    // LOG_MAIN("Start RX DC tracking (CH1)...\n");
    // for (t_cnt = 0; t_cnt < 200; t_cnt++)
    // {
    //     rx2_dc_tracking_task(&g_phy_obj[g_phy_select]);
    //     CHIP_DELAY(1);

    //     if (t_cnt % 50 == 0)
    //     {
    //         LOG_MAIN("DC tracking progress (CH1): %d/200\n", t_cnt);
    //     }
    // }
    // LOG_MAIN("RX DC tracking (CH1) completed.\n");


    // cmd_api_rx_rssi_get(0);
    // cmd_api_rx_rssi_get(1);
    // dump_fpga_rx_path_regs();
    // // dump_rx_ddr_samples(0U, RX_DDR_DUMP_BEATS);

//    cmd_api_tdd_rx_to_wait();
//    AlSys_UDelay(2);
//    cmd_api_tdd_wait_to_alert();
//    AlSys_UDelay(2);
//    cmd_api_tdd_alert_to_tx();
//    AlSys_UDelay(2);
//    cmd_api_tx_tone(TRX_CHN1,1,95160000);
//
//    AlSys_UDelay(2);
//    cmd_api_tdd_tx_to_wait();
//    AlSys_UDelay(2);
//    cmd_api_tdd_wait_to_alert();
//    AlSys_UDelay(2);
//    cmd_api_tdd_alert_to_rx();
    // /* Configure RX self tone before LVDS capture. */
     cfg_rx_self_tone(RX_SELF_TONE_CH);

     if (start_fifo64_to_ddr_capture() == 0) {
        dump_rx_ddr_samples(0, 1024);  // 先看前1024个64-bit beat
    }


    /* Lower RX gain to reduce DC residual, moderate TX power for loopback */
    // cmd_api_rx_gain_mgc_full_tab_index_set(TRX_CHN1, 20);
    // cmd_api_rx_gain_mgc_full_tab_index_set(TRX_CHN2, 20);
    // cmd_api_tx_atten(0, 1);  /* 10 * 0.25 = 2.5 dB attenuation, safe for cable loopback */

    /* DMA path: ADC -> FIFO64 -> DDR (frame-aligned, properly framed IQ) */
//     while (1) {
//         cmd_api_rx_rssi_get(0);
//         cmd_api_rx_rssi_get(1);
//         cmd_api_tdd_rx_to_wait();
//         AlSys_UDelay(2);
//         cmd_api_tdd_wait_to_alert();
//         AlSys_UDelay(2);
//         cmd_api_tdd_alert_to_tx();
//         AlSys_UDelay(2);
//         cmd_api_tx_tone(TRX_CHN1,1,95160000);

//         AlSys_UDelay(2);
//         cmd_api_tdd_tx_to_wait();
//         AlSys_UDelay(2);
//         cmd_api_tdd_wait_to_alert();
//         AlSys_UDelay(2);
//         cmd_api_tdd_alert_to_rx();
// //        if (start_fifo64_to_ddr_capture() != 0) {
// //            LOG_MAIN("ADC->DDR capture failed, retry in 1s.\n");
// //            CHIP_DELAY(1000);
// //            continue;
// //        }
// //        dump_rx_ddr_samples(0U, RX_DDR_PREVIEW_BEATS);
// //        CHIP_DELAY(2000);
//     }


    return 0;
}
