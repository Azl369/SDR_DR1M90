#include "al_axi_uart_lite_hw.h"
AlAxiUartLite_HwConfigStruct AlAxiUartLite_HwConfig[AL_AXI_UART_LITE_NUM_INSTANCE] = {
{
.DeviceId             = 0,
.BaseAddress          = 0x80010000,
.IntrId               = 115,
.BaudRate             = 115200,
.DataWidth            = 8,
.ParityEn             = 0,
.ParityOdd            = 0,
.ParityEven           = 0,
},
{
.DeviceId             = 1,
.BaseAddress          = 0x1f8010000,
.IntrId               = 123,
.BaudRate             = 115200,
.DataWidth            = 8,
.ParityEn             = 0,
.ParityOdd            = 0,
.ParityEven           = 0,
}
};
