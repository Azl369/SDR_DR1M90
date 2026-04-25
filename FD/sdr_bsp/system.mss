{
    "doc": {
        "DOCS_DOXYGEN": {
            "name": "DOCS_DOXYGEN",
            "path": "docs/doxygen",
            "version": "1.0"
        }
    },
    "driver": {
        "PS_DRIVER_ADC": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/adc"
            ],
            "name": "PS_DRIVER_ADC",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_DMA": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/dma",
                "PS_DRIVER_IPC"
            ],
            "name": "PS_DRIVER_DMA",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_DMACAHB": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/dmacahb"
            ],
            "name": "PS_DRIVER_DMACAHB",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_GBE": {
            "depends": [
                "fpsoc/driver/ps_driver/gbe"
            ],
            "name": "PS_DRIVER_GBE",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_GPIO": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/gpio"
            ],
            "name": "PS_DRIVER_GPIO",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_IIC": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/iic",
                "PS_DRIVER_DMACAHB"
            ],
            "name": "PS_DRIVER_IIC",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_IPC": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/ipc"
            ],
            "name": "PS_DRIVER_IPC",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_MMC": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/mmc"
            ],
            "name": "PS_DRIVER_MMC",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_MPU": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/mpu"
            ],
            "name": "PS_DRIVER_MPU",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_PMU": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/pmu"
            ],
            "name": "PS_DRIVER_PMU",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_QSPI": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/qspi",
                "PS_DRIVER_DMACAHB",
                "PS_DRIVER_SPI_NOR"
            ],
            "name": "PS_DRIVER_QSPI",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_SMC": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/smc"
            ],
            "name": "PS_DRIVER_SMC",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_SPI": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/spi",
                "PS_DRIVER_DMACAHB",
                "PS_DRIVER_SPI_NOR"
            ],
            "name": "PS_DRIVER_SPI",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_SPI_NOR": {
            "depends": [
                "fpsoc/driver/ps_driver/spi-nor"
            ],
            "name": "PS_DRIVER_SPI_NOR",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_TC": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/tc"
            ],
            "name": "PS_DRIVER_TC",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_UART": {
            "depends": [
                "fpsoc/driver/ps_driver/uart",
                "PS_DRIVER_DMACAHB"
            ],
            "name": "PS_DRIVER_UART",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_WDT": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/wdt",
                "PS_DRIVER_PMU"
            ],
            "name": "PS_DRIVER_WDT",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "PS_DRIVER_XMON": {
            "Default": true,
            "depends": [
                "fpsoc/driver/ps_driver/xmon"
            ],
            "name": "PS_DRIVER_XMON",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        }
    },
    "library": {
        "LIB_FATFS": {
            "Default": true,
            "depends": [
                "3rdparty/lib/FATFS",
                "PS_DRIVER_MMC"
            ],
            "description": "Version : vR0.14b",
            "libname": "fatfs",
            "name": "LIB_FATFS",
            "settings": {
                "config": "docs/settings/fatfs/ffconf.h",
                "destination": "3rdparty/lib/FATFS/ffconf.h",
                "property": "docs/settings/fatfs/fatfs.json"
            },
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "LIB_GCC": {
            "Default": true,
            "depends": [
                "fpsoc/lib/newlib/gcc"
            ],
            "description": "LIB_GCC",
            "name": "LIB_GCC",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        },
        "LIB_LOG": {
            "Default": true,
            "depends": [
                "fpsoc/lib/log",
                "PS_DRIVER_UART"
            ],
            "description": "LIB_LOG",
            "name": "LIB_LOG",
            "supportedProc": [
                "apu-0",
                "apu-1",
                "rpu"
            ],
            "version": "1.0"
        }
    },
    "os": {
        "depends": [],
        "description": "standalone",
        "name": "standalone",
        "supportedProc": [
            "apu-0",
            "apu-1",
            "rpu"
        ],
        "version": "1.0"
    },
    "processor": {
        "depends": [
            "fpsoc/chip/dr1x90/common",
            "fpsoc/chip/dr1x90/dr1m90",
            "fpsoc/arch/arm",
            "fpsoc/arch/common/inc",
            "fpsoc/inc"
        ],
        "name": "apu-0"
    }
}