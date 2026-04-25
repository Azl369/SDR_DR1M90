#include "spi_rw.h"
#include "al_core.h"
/* ===================== MMIO access ===================== */
static inline void mmio_write32(uint32_t addr, uint32_t val)
{
    *(volatile uint32_t *)addr = val;
}

static inline uint32_t mmio_read32(uint32_t addr)
{
    return *(volatile uint32_t *)addr;
}

static inline void fpga_reg_write32(uint32_t offset, uint32_t val)
{
    mmio_write32(FPGA_REG_BASE + offset, val);
}

static inline uint32_t fpga_reg_read32(uint32_t offset)
{
    return mmio_read32(FPGA_REG_BASE + offset);
}

/* ===================== SPI helper functions ===================== */
void rf_spi_hw_init_once(void)
{
    static int inited = 0;
    uint32_t reg;

    if (inited) {
        return;
    }

    /*
     * REG_SPI_SEL_FMT
     *   bit0   : S_MSB_Flag
     *   bit3:1 : O_SPI_SEL
     * Must be MSB first so that on-wire bytes match the legacy 3-byte frame:
     *   write reg=0x615,val=0x04 -> MOSI = 86 15 04
     *   read  reg=0x615         -> MOSI = 06 15 00
     */
    reg = ((RF_SPI_SEL & 0x7U) << 1) | SPI_SHIFT_MSB_FIRST;
    fpga_reg_write32(REG_SPI_SEL_FMT, reg);

    /* RTL note: SPI_CLK = 250M / (div + 1) / 2 */
    fpga_reg_write32(REG_SPI_DIV, RF_SPI_DIV);

    inited = 1;
}

static inline void rf_spi_set_ctrl(uint32_t rw, uint32_t len)
{
    uint32_t reg;

    /* write 0x40 also clears RD_VALID in the RTL */
    reg = ((len & 0x7U) << 4) | (rw & 0x1U);
    fpga_reg_write32(REG_SPI_CTRL, reg);
}

static int rf_spi_wait_rd_valid(uint32_t timeout_us)
{
    while (timeout_us--) {
        if (fpga_reg_read32(REG_SPI_RD_VALID) & 0x1U) {
            return 0;
        }
        AlSys_UDelay(1);
    }

    return -1;
}

/* ===================== Required low-level functions ===================== */
unsigned int fpga_read_reg(unsigned int reg)
{
    /* reg is treated as byte offset, e.g. reg=0x40 -> BASE+0x40 */
    return fpga_reg_read32(reg);
}

short fpga_write_reg(unsigned int reg, unsigned int val)
{
    /* reg is treated as byte offset, e.g. reg=0x40 -> BASE+0x40 */
    fpga_reg_write32(reg, val);
    return 0;
}

unsigned char spi_read_reg(unsigned short reg)
{
    uint32_t rx;

    rf_spi_hw_init_once();

    reg &= 0x0FFFU;

    /* On-wire equivalent frame (MSB first): 06 15 00 for reg=0x615 */
    rf_spi_set_ctrl(SPI_RW_READ, SPI_LEN_1BYTE);
    fpga_reg_write32(REG_SPI_DATA1, 0x00U);
    fpga_reg_write32(REG_SPI_ADDR_START, reg);

    if (rf_spi_wait_rd_valid(RF_SPI_TIMEOUT_US) != 0) {
        return 0;
    }

    rx = fpga_reg_read32(REG_SPI_RX1);
    return (unsigned char)(rx & 0xFFU);
}

short spi_write_reg(unsigned short reg, unsigned char val)
{
    rf_spi_hw_init_once();

    reg &= 0x0FFFU;

    /* On-wire equivalent frame (MSB first): 86 15 04 for reg=0x615,val=0x04 */
    rf_spi_set_ctrl(SPI_RW_WRITE, SPI_LEN_1BYTE);
    fpga_reg_write32(REG_SPI_DATA1, (uint32_t)val);
    fpga_reg_write32(REG_SPI_ADDR_START, reg);

    /* 24 bits @ 25MHz is about 1us; leave margin */
    AlSys_UDelay(5);

    return 0;
}
