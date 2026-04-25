/*
 * Copyright (c) 2023, Anlogic Inc. and Contributors. All rights reserved.
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */

/**
 * @file    al_spi_master.c
 * @author  Anlogic esw team
 * @version V0.0.1
 * @date    2023-09-01
 * @brief   al spi master example
 * @example al_spi_master.c
 */

/***************************** Include Files *********************************/
#include "al_spi_hal.h"
#include "al_spi_nor.h"

/************************** Constant Definitions *****************************/

/**************************** Type Definitions *******************************/

/***************** Macros (Inline Functions) Definitions *********************/
#define AL_SPI_DEVICE_ID            0

#define RECV_SIZE                   32

/************************** Variable Definitions *****************************/
AL_SPI_HalStruct *Handle;

AL_SPI_ConfigsStruct SpiInitConfigs =
{
    .Mode               = SPI_MASTER_MODE,
    .ProtFormat         = MOTOROLA_SPI,
    .ClockEnum          = SPI_CLK_MODE1,
    .SlvToggleEnum      = SPI_SLV_TOGGLE_DISABLE,
};

AL_U8 SendData[RECV_SIZE] =
{
    0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18,
    0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28,
    0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38,
    0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48
};

AL_U8 RecvData[RECV_SIZE] = { 0x0 };

/************************** Function Prototypes ******************************/

/************************** Function Definitions ******************************/
/**
 * @note Chip SPI MOSI link Master MOSI when Chip as Slave
*/


#define SPI_LEN_1BYTE   (0x0U)  // Bit[14:12]=000
#define SPI_RW_WRITE    (1U)
#define SPI_RW_READ     (0U)

static AL_S32 GC080X_SpiWrite8(AL_SPI_HalStruct *Handle, AL_U16 addr12, AL_U8 data)
{
    AL_U16 ctrl = (SPI_RW_WRITE << 15) | (SPI_LEN_1BYTE << 12) | (addr12 & 0x0FFF);

    AL_U8 tx[3];
    AL_U8 rx[3] = {0};

    tx[0] = (AL_U8)((ctrl >> 8) & 0xFF);
    tx[1] = (AL_U8)( ctrl       & 0xFF);
    tx[2] = data;

    // 一次事务发送 3 byte；rx可不关心但建议接住
    return AlSpi_Hal_TranferDataBlock(Handle, tx, 3, rx, 3, 100000);
}

static AL_S32 GC080X_SpiRead8(AL_SPI_HalStruct *Handle, AL_U16 addr12, AL_U8 *data_out)
{
    AL_U16 ctrl = (SPI_RW_READ << 15) | (SPI_LEN_1BYTE << 12) | (addr12 & 0x0FFF);

    AL_U8 tx[3];
    AL_U8 rx[3] = {0};

    tx[0] = (AL_U8)((ctrl >> 8) & 0xFF);
    tx[1] = (AL_U8)( ctrl       & 0xFF);
    tx[2] = 0x00; // dummy，用来把读数据 clock 出来

    AL_S32 ret = AlSpi_Hal_TranferDataBlock(Handle, tx, 3, rx, 3, 100000);
    if (ret == AL_OK && data_out) {
        *data_out = rx[2]; // 第3个byte为返回数据（常见做法）
    }
    return ret;
}


//AL_S32 main(void)
//{
//    AL_S32 Ret = AL_OK;
//    AL_U8  val = 0;
//
//    AL_LOG(AL_LOG_LEVEL_ERROR, "Start FPSoc Spi Master Test (GC080X format)\r\n");
//
//    // 重要：文档要求“上升沿发数、下降沿采数”，这更像 SPI Mode1（CPOL=0, CPHA=1）。
//    // 你现在配置是 MODE0，如果实测不通，优先把 ClockEnum 改为对应的模式再测。:contentReference[oaicite:3]{index=3}
//
//    Ret = AlSpi_Hal_Init(&Handle, &SpiInitConfigs, (SPI_EventCallBack)AL_NULL, AL_SPI_DEVICE_ID);
//    if (AL_OK != Ret) {
//        AL_LOG(AL_LOG_LEVEL_ERROR, "AlSpi_Hal_Init error, Ret:0x%x\r\n", Ret);
//        return Ret;
//    }
//
//    AlIntr_SetLocalInterrupt(AL_FUNC_ENABLE);
//
//    // full duplex
//    Handle->Dev.Configs.Trans.TransMode = SPI_TX_RX;
//
//    // === 按文档写入寄存器序列（每条建议 delay 1ms）=== :contentReference[oaicite:4]{index=4}
//    GC080X_SpiWrite8(Handle, 0x900, 0x07); AlSys_UDelay(1000);
//    GC080X_SpiWrite8(Handle, 0x901, 0x4F); AlSys_UDelay(1000);
//    GC080X_SpiWrite8(Handle, 0x904, 0xA4); AlSys_UDelay(1000);
//
//    AlSys_UDelay(1000);
//
//    GC080X_SpiWrite8(Handle, 0x816, 0x01); AlSys_UDelay(1000);
//    GC080X_SpiWrite8(Handle, 0x810, 0xC6); AlSys_UDelay(1000);
//    GC080X_SpiWrite8(Handle, 0x802, 0xB9); AlSys_UDelay(1000);
//    GC080X_SpiWrite8(Handle, 0x807, 0x00); AlSys_UDelay(1000);
//    GC080X_SpiWrite8(Handle, 0x615, 0x04); AlSys_UDelay(1000);
//
//    // === 回读验证：读 0x615 看是否为 0x04（文档建议）=== :contentReference[oaicite:5]{index=5}
//    Ret = GC080X_SpiRead8(Handle, 0x615, &val);
//    if (Ret != AL_OK) {
//        AL_LOG(AL_LOG_LEVEL_ERROR, "Read 0x615 failed, Ret:0x%x\r\n", Ret);
//        return Ret;
//    }
//
//    AL_LOG(AL_LOG_LEVEL_INFO, "ReadBack 0x615 = 0x%02x (expect 0x04)\r\n", val);
//    return AL_OK;
//}
