#include "al_axi_quad_spi_hw.h"
AlAxiQspi_HwConfigStruct AlAxiQspi_HwConfig[AL_AXI_QSPI_NUM_INSTANCE] = {
{
.DeviceId             = 0,
.BaseAddress          = 0x88010000,
.IntrId               = 117,
.InputClk             = 25000000,
.IsAsyncClk           = 0,
.AxiType              = 1,
.AxiIdWidth           = 13,
.XipPerfMode          = 0,
.IsXipMode            = 0,
.SlaveNums            = 1,
.SCK_RATIO            = 2,
.SpiMode              = 0,
.FlashType            = 1,
.TransBits            = 8,
.FifoDepth            = 256,
.FlashAddrLen         = 24,
}
};
