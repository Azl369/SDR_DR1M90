/*
 * Copyright (c) 2023, Anlogic Inc. and Contributors. All rights reserved.
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include <stdio.h>
#include <math.h>
#include <time.h>
#include <stdint.h>
#include "al_core.h"
#include <stdlib.h>

/* FPGA_Reg page0 base */
#define FPGA_REG_BASE           (0x80000000UL)

/* LVDS capture registers (added in FPGA_Reg) */
#define REG_CAP_CTRL            (0x24U) /* bit0 rst_n, bit1 en, bit2 clr(pulse) */
#define REG_CAP_STATUS          (0x28U) /* bit0 done, bit1 overflow, bit[15:4] count */
#define REG_CAP_RD_ADDR         (0xBCU) /* readback current rd addr */
#define REG_CAP_DATA            (0xCCU) /* low 12 bits valid */

#define CAP_SAMPLES             (4096U)
#define CAP_DONE_MASK           (1U << 0)
#define CAP_OVF_MASK            (1U << 1)

static inline void FpgaReg_Write32(AL_U32 offset, AL_U32 value)
{
    *(volatile AL_U32 *)(FPGA_REG_BASE + offset) = value;
}

static inline AL_U32 FpgaReg_Read32(AL_U32 offset)
{
    return *(volatile AL_U32 *)(FPGA_REG_BASE + offset);
}

static inline void LvdsCap_SetCtrl(AL_U32 rst_n, AL_U32 en, AL_U32 clr)
{
    AL_U32 v = ((rst_n & 0x1U) << 0) |
               ((en    & 0x1U) << 1) |
               ((clr   & 0x1U) << 2);
    FpgaReg_Write32(REG_CAP_CTRL, v);
}

/* Dump target buffer in DDR (easy for OpenOCD dump_image) */
__attribute__((used, section(".noncacheable"), aligned(64)))
volatile AL_U32 g_lvds_rx_dump[CAP_SAMPLES];

__attribute__((used, section(".noncacheable"), aligned(64)))
volatile AL_U32 g_lvds_rx_meta[8];

AL_S32 main()
{
    const AL_CHAR *str = "OPEN PL AXPROT + LVDS CAPTURE 4096\r\n";
    AL_U32 i;
    AL_U32 status;
    AL_U32 timeout;

    printf("%s", str);

    /* keep your existing setup */
    AL_REG32_WRITE(0xF8801078,0x1110);
    AL_REG32_WRITE(0xF88061B0,0x130);

    /* 1) hold reset */
    LvdsCap_SetCtrl(0U, 0U, 0U);
    AlSys_UDelay(10);

    /* 2) release reset + clear */
    LvdsCap_SetCtrl(1U, 0U, 1U);
    AlSys_UDelay(10);
    LvdsCap_SetCtrl(1U, 0U, 0U);

    /* 3) start capture */
    LvdsCap_SetCtrl(1U, 1U, 0U);

    /* 4) wait done (timeout ~200ms) */
    timeout = 200000U;
    do {
        status = FpgaReg_Read32(REG_CAP_STATUS);
        if (status & CAP_DONE_MASK) {
            break;
        }
        AlSys_UDelay(1);
    } while (--timeout);

    /* 5) stop capture */
    LvdsCap_SetCtrl(1U, 0U, 0U);

    /* 6) read out 4096 samples */
    for (i = 0; i < CAP_SAMPLES; i++) {
        FpgaReg_Write32(REG_CAP_STATUS, i); /* write rd_addr via 0x28 */
        g_lvds_rx_dump[i] = (FpgaReg_Read32(REG_CAP_DATA) & 0xFFFU);
    }

    /* metadata for offline check */
    g_lvds_rx_meta[0] = 0x4C564453U;              /* 'LVDS' */
    g_lvds_rx_meta[1] = CAP_SAMPLES;
    g_lvds_rx_meta[2] = status;
    g_lvds_rx_meta[3] = FpgaReg_Read32(REG_CAP_RD_ADDR);
    g_lvds_rx_meta[4] = (timeout == 0U) ? 1U : 0U;
    g_lvds_rx_meta[5] = (status & CAP_OVF_MASK) ? 1U : 0U;
    g_lvds_rx_meta[6] = g_lvds_rx_dump[0];
    g_lvds_rx_meta[7] = g_lvds_rx_dump[CAP_SAMPLES - 1U];

    printf("LVDS capture done. status=0x%08x timeout=%u ovf=%u\r\n",
           status, (unsigned int)(timeout == 0U), (unsigned int)((status & CAP_OVF_MASK) ? 1U : 0U));
    printf("g_lvds_rx_dump addr = 0x%llx, size = 0x%x bytes\r\n",
           (unsigned long long)(uintptr_t)g_lvds_rx_dump, (unsigned int)(sizeof(g_lvds_rx_dump)));
    printf("g_lvds_rx_meta addr = 0x%llx, size = 0x%x bytes\r\n",
           (unsigned long long)(uintptr_t)g_lvds_rx_meta, (unsigned int)(sizeof(g_lvds_rx_meta)));

    return 0;
}
