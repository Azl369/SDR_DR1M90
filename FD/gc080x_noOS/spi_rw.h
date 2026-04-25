#ifndef SPI_RW_H
#define SPI_RW_H

#ifdef __cplusplus
extern "C" {
#endif

#include <stdint.h>
#include "al_core.h"
/* ===================== User Configuration ===================== */
#ifndef FPGA_REG_BASE
#define FPGA_REG_BASE           (0x80000000UL)
#endif

/* FPGA_Reg internal SPI control registers */
#define REG_SPI_CTRL            (0x40U) /* bit0=wr_flag, bit[6:4]=burst_num */
#define REG_SPI_DATA1           (0x44U)
#define REG_SPI_ADDR_START      (0x64U) /* write address also starts SPI */
#define REG_SPI_DIV             (0x68U)
#define REG_SPI_RD_VALID        (0x6CU)
#define REG_SPI_SEL_FMT         (0x70U) /* bit0=MSB/LSB, bit[3:1]=SPI_SEL */
#define REG_SPI_RX1             (0x74U)

/* SPI protocol */
#define SPI_RW_READ             (0U)
#define SPI_RW_WRITE            (1U)
#define SPI_LEN_1BYTE           (0U) /* 000 */

#define SPI_SHIFT_LSB_FIRST     (0U)
#define SPI_SHIFT_MSB_FIRST     (1U)

#ifndef RF_SPI_SEL
#define RF_SPI_SEL              (0U)
#endif

#ifndef RF_SPI_DIV
#define RF_SPI_DIV              (4U)   /* 250M/(4+1)/2 = 25MHz */
#endif

#ifndef RF_SPI_TIMEOUT_US
#define RF_SPI_TIMEOUT_US       (100000U)
#endif

// /* ===================== Platform Hook ===================== */
// /* Provide this function in your BSP/platform layer. */
// extern void AlSys_UDelay(unsigned int us);

/* ===================== FPGA Avalon-MM direct access ===================== */
unsigned int fpga_read_reg(unsigned int reg);
short fpga_write_reg(unsigned int reg, unsigned int val);

/* ===================== External SPI chip access via FPGA_Reg SPI master ===================== */
unsigned char spi_read_reg(unsigned short reg);
short spi_write_reg(unsigned short reg, unsigned char val);

/* Optional explicit init; spi_read_reg/spi_write_reg also lazy-init automatically. */
void rf_spi_hw_init_once(void);

#ifdef __cplusplus
}
#endif

#endif /* SPI_RW_H */
