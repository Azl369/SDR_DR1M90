#include "al_axi_vdma_hw.h"
AlAxiVdma_HwConfigStruct AlAxiVdma_HwConfig[AL_AXI_VDMA_NUM_INSTANCE] = {
{
.DeviceId               = 0,
.BaseAddress            = 0x800b0000,
.MaxFrameStoreNum       = 5,
.HasMm2s                = 1,
.Mm2s_IntrId            = 120,
.Mm2sMmDataWidth        = 64,
.Mm2sBurstSize          = 16,
.Mm2sStreamDataWidth    = 32,
.Mm2sLineBufferDepth    = 2048,
.Mm2sFsyncOptions       = 0,
.Mm2sGenlockMode        = 3,
.Mm2sHasDRE             = 0,
.HasS2Mm                = 1,
.S2Mm_IntrId            = 121,
.S2MmMmDataWidth        = 64,
.S2MmBurstSize          = 16,
.S2MmStreamDataWidth    = 32,
.S2MmLineBufferDepth    = 2048,
.S2MmFsyncOptions       = 0,
.S2MmGenlockMode        = 2,
.S2MmHasDRE             = 0,
.HasVFlip               = 0,
.AddrWidth              = 32,
}
};
