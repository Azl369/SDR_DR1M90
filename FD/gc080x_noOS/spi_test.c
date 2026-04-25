#include <stdio.h>
#include <stdint.h>

#include "spi_rw.h"
#include "al_log.h"

#define SPI_TEST_LOG(fmt, ...)  AL_LOG(AL_LOG_LEVEL_ERROR, fmt, ##__VA_ARGS__)

int spi_basic_test(void)
{
    uint8_t rd_val = 0;

    SPI_TEST_LOG("\n");
    SPI_TEST_LOG("=================================\n");
    SPI_TEST_LOG("SPI sequence test start\n");
    SPI_TEST_LOG("=================================\n");

    /* 按原始初始化顺序执行 */

    SPI_TEST_LOG("W 0x900 = 0x07\n");
    spi_write_reg(0x900, 0x07);
    AlSys_UDelay(1000);

    SPI_TEST_LOG("W 0x901 = 0x4F\n");
    spi_write_reg(0x901, 0x4F);
    AlSys_UDelay(1000);

    SPI_TEST_LOG("W 0x904 = 0xA4\n");
    spi_write_reg(0x904, 0xA4);
    AlSys_UDelay(1000);

    /* 原代码这里有一个额外延时 */
    AlSys_UDelay(1000);

    SPI_TEST_LOG("W 0x816 = 0x01\n");
    spi_write_reg(0x816, 0x01);
    AlSys_UDelay(1000);

    SPI_TEST_LOG("W 0x810 = 0xC6\n");
    spi_write_reg(0x810, 0xC6);
    AlSys_UDelay(1000);

    SPI_TEST_LOG("W 0x802 = 0xB9\n");
    spi_write_reg(0x802, 0xB9);
    AlSys_UDelay(1000);

    SPI_TEST_LOG("W 0x807 = 0x00\n");
    spi_write_reg(0x807, 0x00);
    AlSys_UDelay(1000);

    SPI_TEST_LOG("W 0x615 = 0x04\n");
    spi_write_reg(0x615, 0x04);
    AlSys_UDelay(1000);

    /* 最后回读寄存器验证 */

    rd_val = spi_read_reg(0x615);

    SPI_TEST_LOG("R 0x615 -> 0x%02X\n", rd_val);

    if (rd_val != 0x04)
    {
        SPI_TEST_LOG("SPI TEST FAIL\n");
        SPI_TEST_LOG("Expect: 0x04\n");
        SPI_TEST_LOG("Read  : 0x%02X\n", rd_val);
        return -1;
    }

    SPI_TEST_LOG("SPI TEST PASS\n");

    return 0;
}