#include "al_axi_iic_hw.h"
AlAxiIic_HwConfigStruct AlAxiIic_HwConfig[AL_AXI_IIC_NUM_INSTANCE] = {
{
.DeviceId             = 0,
.BaseAddress          = 0x80090000,
.IntrId               = 116,
.InputClk             = 75000000,
},
{
.DeviceId             = 1,
.BaseAddress          = 0x1f8020000,
.IntrId               = 124,
.InputClk             = 75000000,
}
};
