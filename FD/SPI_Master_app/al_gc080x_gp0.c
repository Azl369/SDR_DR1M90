/*
 * GC080X via PS -> GP0 -> AXI-Lite2Avalon-MM -> FPGA_Reg -> SPI
 *
 * 逻辑分析仪对照说明：
 *
 * 原始 3-byte SPI 报文定义：
 *   ctrl[15]    = R/W, 1=write, 0=read
 *   ctrl[14:12] = LEN, 000=1byte
 *   ctrl[11:0]  = ADDR[11:0]
 *
 * 线上发送顺序（MSB first）：
 *   Byte0 = ctrl[15:8] = {R/W, LEN[2:0], ADDR[11:8]}
 *   Byte1 = ctrl[7:0]  = ADDR[7:0]
 *   Byte2 = DATA[7:0]  (读时通常是 dummy 0x00)
 *
 * 例如：
 *   写 addr=0x615, data=0x04
 *   ctrl = 0x8615
 *   MOSI 应看到: 86 15 04
 *
 *   读 addr=0x615
 *   ctrl = 0x0615
 *   MOSI 应看到: 06 15 00
 */

#include "al_core.h"
#include "al_log.h"
//#include "al_types.h"
//#include "al_sys.h"

/************************** Base + Register Map ******************************/
#define FPGA_REG_BASE           (0x80000000UL)

/* FPGA_Reg page0 SPI registers */
#define REG_SPI_CTRL            (0x40U) /* bit0=wr_flag, bit[6:4]=burst_num */
#define REG_SPI_DATA1           (0x44U)
#define REG_SPI_DATA2           (0x48U)
#define REG_SPI_DATA3           (0x4CU)
#define REG_SPI_DATA4           (0x50U)
#define REG_SPI_DATA5           (0x54U)
#define REG_SPI_DATA6           (0x58U)
#define REG_SPI_DATA7           (0x5CU)
#define REG_SPI_DATA8           (0x60U)
#define REG_SPI_ADDR_START      (0x64U) /* 写地址同时触发 SPI */
#define REG_SPI_DIV             (0x68U)
#define REG_SPI_RD_VALID        (0x6CU)
#define REG_SPI_SEL_FMT         (0x70U) /* bit0=MSB/LSB, bit[3:1]=SPI_SEL */
#define REG_SPI_RX1             (0x74U)
#define REG_SPI_RX2             (0x78U)
#define REG_SPI_RX3             (0x7CU)
#define REG_SPI_RX4             (0x80U)
#define REG_SPI_RX5             (0x84U)
#define REG_SPI_RX6             (0x88U)
#define REG_SPI_RX7             (0x8CU)
#define REG_SPI_RX8             (0x90U)

/************************** Protocol Definitions *****************************/
#define SPI_RW_READ             (0U)
#define SPI_RW_WRITE            (1U)

#define SPI_LEN_1BYTE           (0U)    /* 000 */

/* REG_SPI_SEL_FMT bit0 */
#define SPI_SHIFT_LSB_FIRST     (0U)
#define SPI_SHIFT_MSB_FIRST     (1U)

/* 根据板级连接修改 */
#define GC080X_SPI_SEL          (0U)

/* 超时 */
#define GC080X_SPI_TIMEOUT_US   (100000U)

/************************** MMIO *********************************************/
static inline void FpgaReg_Write32(AL_U32 offset, AL_U32 value)
{
    *(volatile AL_U32 *)(FPGA_REG_BASE + offset) = value;
}

static inline AL_U32 FpgaReg_Read32(AL_U32 offset)
{
    return *(volatile AL_U32 *)(FPGA_REG_BASE + offset);
}

/************************** Debug Helper *************************************/
/*
 * 仅用于打印“理论线上 SPI 报文”，方便和逻辑分析仪对照。
 *
 * 例如：
 *   rw=1,len=0,addr=0x615,data=0x04
 *   打印结果应为 86 15 04
 */
static void GC080X_DumpFrame(AL_U32 rw, AL_U32 len, AL_U16 addr12, AL_U8 data)
{
    AL_U16 ctrl;
    AL_U8 b0, b1, b2;

    ctrl = (AL_U16)(((rw & 0x1U) << 15) |
                    ((len & 0x7U) << 12) |
                    (addr12 & 0x0FFFU));

    b0 = (AL_U8)((ctrl >> 8) & 0xFFU);
    b1 = (AL_U8)( ctrl       & 0xFFU);
    b2 = data;

    AL_LOG(AL_LOG_LEVEL_INFO,
           "Expect MOSI bytes: %02X %02X %02X\r\n",
           b0, b1, b2);
}

/************************** SPI HW Config ************************************/
/*
 * RTL 对照：
 *   REG_SPI_SEL_FMT bit0   -> S_MSB_Flag
 *   REG_SPI_SEL_FMT bit3:1 -> O_SPI_SEL
 *
 * 必须用 MSB first，否则线上字节序会不等价于原始 tx[0]/tx[1]/tx[2]
 */
static void GC080X_SpiHwInit(void)
{
    AL_U32 reg;

    reg = ((GC080X_SPI_SEL & 0x7U) << 1) | SPI_SHIFT_MSB_FIRST;
    FpgaReg_Write32(REG_SPI_SEL_FMT, reg);

    /*
     * RTL 注释：
     * SPI_CLK = 250M / (div + 1) / 2
     * div = 4 => 25MHz
     */
    FpgaReg_Write32(REG_SPI_DIV, 4U);
}

/*
 * 设置控制字段，同时清 RD_VALID。
 *
 * RTL:
 *   写 0x40:
 *     bit0   -> S_wr_flag
 *     bit6:4 -> S_burst_num
 *   且 S_RD_VALID <= 0
 */
static void GC080X_SetCtrl(AL_U32 rw, AL_U32 len)
{
    AL_U32 reg;

    reg = ((len & 0x7U) << 4) | (rw & 0x1U);
    FpgaReg_Write32(REG_SPI_CTRL, reg);
}

static AL_S32 GC080X_WaitRdValid(AL_U32 timeout_us)
{
    while (timeout_us--) {
        if (FpgaReg_Read32(REG_SPI_RD_VALID) & 0x1U) {
            return AL_OK;
        }
        AlSys_UDelay(1);
    }

    return AL_ERROR;
}

/************************** SPI Access ***************************************/
/*
 * 写 1 byte
 *
 * 软件语义等价于原始：
 *
 *   ctrl  = (1 << 15) | (0 << 12) | addr12;
 *   tx[0] = ctrl[15:8];
 *   tx[1] = ctrl[7:0];
 *   tx[2] = data;
 *
 * 在 RTL + MSB first 下，线上最终等价为：
 *   Byte0 = {wr_flag, burst_num, addr[11:8]}
 *   Byte1 = addr[7:0]
 *   Byte2 = data
 *
 * 逻辑分析仪示例：
 *   GC080X_SpiWrite8(0x615, 0x04)
 *   MOSI 应看到：86 15 04
 */
static AL_S32 GC080X_SpiWrite8(AL_U16 addr12, AL_U8 data)
{
    if ((addr12 & 0xF000U) != 0U) {
        return AL_ERROR;
    }

    GC080X_DumpFrame(SPI_RW_WRITE, SPI_LEN_1BYTE, addr12, data);

    GC080X_SetCtrl(SPI_RW_WRITE, SPI_LEN_1BYTE);
    FpgaReg_Write32(REG_SPI_DATA1, (AL_U32)data);
    FpgaReg_Write32(REG_SPI_ADDR_START, (AL_U32)(addr12 & 0x0FFFU));

    /*
     * RTL 无单独 done 位。
     * 24bit @25MHz 约 0.96us，留 5us 裕量。
     */
    AlSys_UDelay(5);

    return AL_OK;
}

/*
 * 读 1 byte
 *
 * 软件语义等价于原始：
 *
 *   ctrl  = (0 << 15) | (0 << 12) | addr12;
 *   tx[0] = ctrl[15:8];
 *   tx[1] = ctrl[7:0];
 *   tx[2] = 0x00;
 *
 * 逻辑分析仪示例：
 *   GC080X_SpiRead8(0x615, &val)
 *   MOSI 应看到：06 15 00
 *
 * MISO：
 *   下降沿采样，最终回到 REG_SPI_RX1[7:0]
 */
static AL_S32 GC080X_SpiRead8(AL_U16 addr12, AL_U8 *data_out)
{
    AL_U32 rx;

    if (data_out == AL_NULL) {
        return AL_ERROR;
    }

    if ((addr12 & 0xF000U) != 0U) {
        return AL_ERROR;
    }

    GC080X_DumpFrame(SPI_RW_READ, SPI_LEN_1BYTE, addr12, 0x00U);

    GC080X_SetCtrl(SPI_RW_READ, SPI_LEN_1BYTE);
    FpgaReg_Write32(REG_SPI_DATA1, 0x00U); /* dummy data */
    FpgaReg_Write32(REG_SPI_ADDR_START, (AL_U32)(addr12 & 0x0FFFU));

    if (GC080X_WaitRdValid(GC080X_SPI_TIMEOUT_US) != AL_OK) {
        return AL_ERROR;
    }

    rx = FpgaReg_Read32(REG_SPI_RX1);
    *data_out = (AL_U8)(rx & 0xFFU);

    return AL_OK;
}

/************************** Optional Wrapper *********************************/
static AL_S32 GC080X_WriteReg(AL_U16 reg, AL_U8 val)
{
    return GC080X_SpiWrite8(reg, val);
}

static AL_S32 GC080X_ReadReg(AL_U16 reg, AL_U8 *val)
{
    return GC080X_SpiRead8(reg, val);
}

/************************** Test Main ****************************************/
AL_S32 main(void)
{
    AL_S32 Ret;
    AL_U8 val = 0;

    AL_LOG(AL_LOG_LEVEL_INFO, "GC080X FPGA_Reg SPI test start\r\n");

    GC080X_SpiHwInit();

    /*
     * 逻辑分析仪重点检查：
     * 1) 写 0x615 = 0x04 时，MOSI 是否为 86 15 04
     * 2) 读 0x615 时，MOSI 是否为 06 15 00
     * 3) CS/EN 是否在事务期间有效
     * 4) MISO 是否在下降沿被正确采样
     */

    Ret = GC080X_WriteReg(0x900, 0x07);
    if (Ret != AL_OK) goto FAIL;
    AlSys_UDelay(1000);

    Ret = GC080X_WriteReg(0x901, 0x4F);
    if (Ret != AL_OK) goto FAIL;
    AlSys_UDelay(1000);

    Ret = GC080X_WriteReg(0x904, 0xA4);
    if (Ret != AL_OK) goto FAIL;
    AlSys_UDelay(1000);

    Ret = GC080X_WriteReg(0x816, 0x01);
    if (Ret != AL_OK) goto FAIL;
    AlSys_UDelay(1000);

    Ret = GC080X_WriteReg(0x810, 0xC6);
    if (Ret != AL_OK) goto FAIL;
    AlSys_UDelay(1000);

    Ret = GC080X_WriteReg(0x802, 0xB9);
    if (Ret != AL_OK) goto FAIL;
    AlSys_UDelay(1000);

    Ret = GC080X_WriteReg(0x807, 0x00);
    if (Ret != AL_OK) goto FAIL;
    AlSys_UDelay(1000);

    Ret = GC080X_WriteReg(0x615, 0x04);
    if (Ret != AL_OK) goto FAIL;
    AlSys_UDelay(1000);

    Ret = GC080X_ReadReg(0x615, &val);
    if (Ret != AL_OK) {
        AL_LOG(AL_LOG_LEVEL_ERROR, "Read 0x615 failed, Ret=0x%x\r\n", Ret);
        return Ret;
    }

    AL_LOG(AL_LOG_LEVEL_INFO,
           "ReadBack reg 0x615 = 0x%02x, expect 0x04\r\n", val);

    return AL_OK;

FAIL:
    AL_LOG(AL_LOG_LEVEL_ERROR, "GC080X SPI access failed, Ret=0x%x\r\n", Ret);
    return Ret;
}
