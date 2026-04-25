# (0) include config file

# (1.1) add submodule resource file
C_SRCS += $(wildcard ./class/cdc/usbd_cdc_acm.c)   \
	  $(wildcard ./class/msc/*.c)              \
	  $(wildcard ./class/hub/*.c)              \
	  $(wildcard ./common/*.c)                 \
	  $(wildcard ./core/*.c)                   \
	  $(wildcard ./osal/al_usb_osal.c)         \
	  $(wildcard ./port/dwc2/usb_dc_dwc2.c)    \
	  $(wildcard ./port/dwc2/usb_hc_dwc2.c)    \
	  $(wildcard ./fs/fatfs/ffs_cherryusb.c)

# (1.2) add submodule include file to /bsp/inc for calling
INC_DIR += common    \
	   port/dwc2 \
	   core      \
	   class/cdc \
	   class/msc \
	   class/hub \
	   ../FATFS  \
	   config    \
	   osal

# (3) set specificity FLAGS
LIBNAME := cherryusb_driver

# (2) compile and return obj-y
# include $(SDK_ROOT)/tools/make/rules.mk

include ../../../tools/make/rules.mk
