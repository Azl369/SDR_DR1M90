#include "al_axi_dma_hw.h"
AlAxiDma_HwConfigStruct AlAxiDma_HwConfig[AL_AXI_DMA_NUM_INSTANCE] = {
{
.DeviceId               = 0,
.BaseAddress            = 0x80020000,
.AddrWidth              = 32,
.EnableMicroMode        = 0,
.DmaMode                = 1,
.BufferlenWidth         = 26,
.IntrNum_Mm2s           = 118,
.HasMm2s                = 1,
.HasMm2sDRE             = 1,
.Mm2sMemoryMapDataWidth = 64,
.Mm2sStreamDataWidth    = 32,
.Mm2sBurstSize          = 16,
.IntrNum_S2mm           = 119,
.HasS2mm                = 1,
.HasS2mmDRE             = 1,
.S2mmMemoryMapDataWidth = 64,
.S2mmStreamDataWidth    = 32,
.S2mmBurstSize          = 16,
}
};
