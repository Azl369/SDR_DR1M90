init
source [find mem_helper.tcl]
proc mask_write {addr mask val } {
	set old_val [mrw $addr]
	set new_val [expr {($val & $mask) | ($old_val & (~$mask))}]
	mww $addr $new_val
}


proc write {addr val } {
	set old_val [mrw $addr]
	set new_val $val
	mww $addr $new_val
}

set POLL_MAX_TIMES 1000
proc mask_poll {addr mask val } {
	set index 0
	set old [mrw $addr]
	set flag [expr {$old & $mask}]
	while { $flag != $val} { 
		if { $index == $::POLL_MAX_TIMES } { 
			puts "Info : mask poll timeout: " $addr
			break 
		}
		set old [mrw $addr]
		set flag [expr {$old & $mask}]
		incr index  1
	}	
}

# config ddr using elf start -->
proc wait_ddr_init {} {
	set t [target current]
	for {set j 0} {$j < 5} {incr j}  {
		halt
		set DFISTAT [expr {[mrw 0xf84211bc] & 0x1}]
		set STAT	[expr {[mrw 0xf8421004] & 0x7}]

		if {($DFISTAT == 1) && ($STAT != 0)} {
			puts "Info : DDR initialization: Completed"
			break
		} else {
			resume
			puts "Info : DDR initialization... "
			sleep 1000
		}
	}
	if {$j > 5} {
		puts "Error : DDR initialization: Failed"
	}
	halt
}

set ROW_COL_BANK                    0
set ROW_BANK_COL                    1
set BANK_ROW_COL                    2

set DDR4                            4
set DDR3                            3

set Internal                        0
set External                        1

set x16                            16
set x8                              8

set DDR3_800D                       0
set DDR3_800E                       1
set DDR3_1066E                      2
set DDR3_1066F                      3
set DDR3_1066G                      4
set DDR3_1333F                      5
set DDR3_1333G                      6
set DDR3_1333H                      7
set DDR3_1333J                      8
set DDR4_1600J                      9
set DDR4_1600K                     10
set DDR4_1600L                     11

set NONE                            0
set WDM                             1
set RDBI                            1

set AARCH64                         0
set RISCV                           1
set p_arch                   $AARCH64

set NONE                        0
set SideBand                    1
set Inline                      2

set DDRC_ADDR_MAP       $ROW_COL_BANK
set DDRC_COMP_DENSITY            4096
set DDRC_SPEED_BIN        $DDR3_1066G
set DDRC_COMP_TYPE               $x16
set DDRC_ECC_EN                 $NONE
set DDRC_IO_VOL            0x3FC00000
set DDRC_PZQ_CONF                   0
set DDRC_RDBI                       0
set DDRC_DDR_SPEED               1066
set DDRC_TRAINING_EN                0
set DDRC_DELAY_B0_AC       0x00000000
set DDRC_DELAY_B0_DQ       0x00000000
set DDRC_DELAY_B1_AC       0x00000000
set DDRC_DELAY_B1_DQ       0x00000000
set DDRC_DELAY_B2_AC       0x00000000
set DDRC_DELAY_B2_DQ       0x00000000
set DDRC_DELAY_B3_AC       0x00000000
set DDRC_DELAY_B3_DQ       0x00000000
set DDRC_DDR_TYPE               $DDR3
set DDRC_VREF               $Internal
set DDRC_WDM_WDBI               $NONE
set DDRC_DQ_WIDTH                  32
set DDRPS_ENABLE                    1
set OSC_CLK                  33333333

set p_osc_clk          33330000
set p_type             3       
set p_speed            1066    
set p_dq_width         32      
set p_io_vol           1    
set p_verf             0       
set p_pzq              0       
set p_dram_width       8       
set p_speed_bin_index  4       
set p_wdbi             1       
set p_rdbi             0       
set p_dram_density     4096    
set p_ecc              0       
set p_addr_map         0       
set p_training         0       
set p_byte0_ac_dely    0     
set p_byte0_dqs_dely   0     
set p_byte1_ac_dely    0     
set p_byte1_dqs_dely   0     
set p_byte2_ac_dely    0     
set p_byte2_dqs_dely   0 
set p_byte3_ac_dely    0
set p_byte3_dqs_dely   0 
set p_ddr_dram_drv    		40
set p_ddr_dram_odt	  		40
set p_ddr_host_drv_for_ac	40
set p_ddr_host_drv_for_dx	40
set p_ddr_host_odt_for_dx	40
set p_uart_select		1

if {([info exists LOG_DEV]) && ($LOG_DEV == 0)} {
	set p_uart_select 0
} 
puts  "info : LOG_DEV is : UART $p_uart_select"

# (1)
if {[info exists DDRC_ADDR_MAP]} {
	set p_addr_map $DDRC_ADDR_MAP
} 

# (2)
if {[info exists DDRC_COMP_DENSITY]} {
	set p_dram_density $DDRC_COMP_DENSITY
} 

# (3)
if {[info exists DDRC_SPEED_BIN]} {
	set p_speed_bin_index $DDRC_SPEED_BIN
} 

# (4)
if {[info exists DDRC_COMP_TYPE]} {
	set p_dram_width $DDRC_COMP_TYPE
} 

# (5)
if {[info exists DDRC_IO_VOL]} {
	set p_io_vol $DDRC_IO_VOL
} 

# (6)
if {[info exists DDRC_PZQ_CONF]} {
	set p_pzq $DDRC_PZQ_CONF
} 

# (7)
if {[info exists DDRC_DDR_SPEED]} {
	set p_speed $DDRC_DDR_SPEED
} 

# (8)
if {[info exists DDRC_TRAINING_EN]} {
	set p_training $DDRC_TRAINING_EN
} 

# (9)
if {[info exists DDRC_DELAY_B0_AC]} {
	set p_byte0_ac_dely $DDRC_DELAY_B0_AC
} 

# (10)
if {[info exists DDRC_DELAY_B0_DQ]} {
	set p_byte0_dqs_dely $DDRC_DELAY_B0_DQ
} 

# (11)
if {[info exists DDRC_DELAY_B1_AC]} {
	set p_byte1_ac_dely $DDRC_DELAY_B1_AC
} 

# (12)
if {[info exists DDRC_DELAY_B1_DQ]} {
	set p_byte1_dqs_dely $DDRC_DELAY_B1_DQ
} 

# (13)
if {[info exists DDRC_DELAY_B2_AC]} {
	set p_byte2_ac_dely $DDRC_DELAY_B2_AC
} 

# (14)
if {[info exists DDRC_DELAY_B2_DQ]} {
	set p_byte2_dqs_dely $DDRC_DELAY_B2_DQ
} 

# (15)
if {[info exists DDRC_DELAY_B3_AC]} {
	set p_byte3_ac_dely $DDRC_DELAY_B3_AC
} 

# (16)
if {[info exists DDRC_DELAY_B3_DQ]} {
	set p_byte3_dqs_dely $DDRC_DELAY_B3_DQ
} 

# (17)
if {[info exists DDRC_DDR_TYPE]} {
	set p_type $DDRC_DDR_TYPE
} 

# (18)
if {[info exists DDRC_VREF]} {
	set p_verf $DDRC_VREF
} 

# (19)
if {[info exists DDRC_WDM_WDBI]} {
	set p_wdbi $DDRC_WDM_WDBI
} 

# (20)
if {[info exists DDRC_DQ_WIDTH]} {
	set p_dq_width $DDRC_DQ_WIDTH
} 

# (21)
if {[info exists OSC_CLK]} {
	set p_osc_clk $OSC_CLK
} 

# (22)
if {[info exists DDRC_RDBI]} {
	set p_rdbi $DDRC_RDBI
} 

# (23)
if {[info exists DDRC_ECC_EN]} {
	set p_ecc $DDRC_ECC_EN
} 

# (24)
if {[info exists FD_PARA_DRAM_DRV]} {
	set p_ddr_dram_drv $FD_PARA_DRAM_DRV
} 

# (25)
if {[info exists FD_PARA_DRAM_ODT]} {
	set p_ddr_dram_odt $FD_PARA_DRAM_ODT
} 

# (26)
if {[info exists FD_PARA_HOST_DRV_AC]} {
	set p_ddr_host_drv_for_ac $FD_PARA_HOST_DRV_AC
} 

# (27)
if {[info exists FD_PARA_HOST_DRV_DX]} {
	set p_ddr_host_drv_for_dx $FD_PARA_HOST_DRV_DX
} 

# (28)
if {[info exists FD_PARA_HOST_ODT_DX]} {
	set p_ddr_host_odt_for_dx $FD_PARA_HOST_ODT_DX
} 

proc ddr_init { } {
	set DFISTAT [expr {[mrw 0xf84211bc] & 0x1}]
	set STAT	[expr {[mrw 0xf8421004] & 0x7}]

	if {($DFISTAT == 1) && ($STAT != 0)} {
		puts "info : Config DDR, Skip, DDR is ready."
	} else {
		puts "info : Config DDR register"
		if {[file exists  $::env(IDE_ROOT_PATH)/tools/data/dr1m90_ddr_init.elf]} {
			load_image $::env(IDE_ROOT_PATH)/tools/data/dr1m90_ddr_init.elf
		} elseif {[file exists  $::env(IDE_ROOT_PATH)/tools/data/soc_aarch64_90_ddr_init.elf]} {
			load_image $::env(IDE_ROOT_PATH)/tools/data/soc_aarch64_90_ddr_init.elf
		} else {
			puts "Error : cannot find ddr_init.elf file"
			return
		}
		mww 0x61030000 $::p_osc_clk
		mww 0x61030004 $::p_type
		mww 0x61030008 $::p_speed
		mww 0x6103000c $::p_dq_width 
		mww 0x61030010 $::p_io_vol  
		mww 0x61030014 $::p_verf
		mww 0x61030018 $::p_pzq
		mww 0x6103001c $::p_dram_width
		mww 0x61030020 $::p_speed_bin_index
		mww 0x61030024 $::p_wdbi
		mww 0x61030028 $::p_rdbi
		mww 0x6103002c $::p_dram_density
		mww 0x61030030 $::p_ecc
		mww 0x61030034 $::p_addr_map
		mww 0x61030038 $::p_training
		mww 0x6103003c $::p_byte0_ac_dely
		mww 0x61030040 $::p_byte0_dqs_dely
		mww 0x61030044 $::p_byte1_ac_dely
		mww 0x61030048 $::p_byte1_dqs_dely
		mww 0x6103004c $::p_byte2_ac_dely
		mww 0x61030050 $::p_byte2_dqs_dely
		mww 0x61030054 $::p_byte3_ac_dely
		mww 0x61030058 $::p_byte3_dqs_dely
		mww 0x6103005c $::p_ddr_dram_drv
		mww 0x61030060 $::p_ddr_dram_odt
		mww 0x61030064 $::p_ddr_host_drv_for_ac
		mww 0x61030068 $::p_ddr_host_drv_for_dx
		mww 0x6103006c $::p_ddr_host_odt_for_dx
		mww 0x61030070 $::p_arch
		mww 0x61030100 $::p_uart_select

		resume 0x61000000
		wait_ddr_init
	}
}
# config ddr using elf end <--

# (0) config system
proc config_system { } {
	# Config pin, fix to LVCMOS 1.8V
	# register: IO_BANK200_REF.bank200_mc1_force_dtc = 0x1
	# 0xF8803c00[5:4] = 0x1
	mask_write 0xF8803c00 0x00000030 0x00000010

	# Config pin, fix to LVCMOS 1.8V
	# register: IO_BANK201_REF.bank201_mc1_force_dtc = 0x1
	# 0xF8803c04[5:4] = 0x1
	mask_write 0xF8803c04 0x00000030 0x00000010

	# Config NPU, status: Disable
	# register: CFG_CTRL_NPU.ctrl_npu = 0x0
	# 0xF88001B8[1:0] = 0x0
	mask_write 0xF88001B8 0x00000003 0x00000000

}

# (1) config psio
proc config_psio { } {
	# Config qspi_ss1_n_Dot_Enable, PS IO 1->FUNCSEL: Quad_SPI_Flash
	# register: FUNCSEL_PS_MIO_1.funcsel_ps_mio_1 = 0x0
	# 0xf8803004[3:0] = 0x0
	write 0xf8803004 0x00000000
	# Config qspi_ss1_n_Dot_Enable, PS IO 2->FUNCSEL: Quad_SPI_Flash
	# register: FUNCSEL_PS_MIO_2.funcsel_ps_mio_2 = 0x0
	# 0xf8803008[3:0] = 0x0
	write 0xf8803008 0x00000000
	# Config qspi_ss1_n_Dot_Enable, PS IO 3->FUNCSEL: Quad_SPI_Flash
	# register: FUNCSEL_PS_MIO_3.funcsel_ps_mio_3 = 0x0
	# 0xf880300c[3:0] = 0x0
	write 0xf880300c 0x00000000
	# Config qspi_ss1_n_Dot_Enable, PS IO 4->FUNCSEL: Quad_SPI_Flash
	# register: FUNCSEL_PS_MIO_4.funcsel_ps_mio_4 = 0x0
	# 0xf8803010[3:0] = 0x0
	write 0xf8803010 0x00000000
	# Config qspi_ss1_n_Dot_Enable, PS IO 5->FUNCSEL: Quad_SPI_Flash
	# register: FUNCSEL_PS_MIO_5.funcsel_ps_mio_5 = 0x0
	# 0xf8803014[3:0] = 0x0
	write 0xf8803014 0x00000000
	# Config qspi_ss1_n_Dot_Enable, PS IO 6->FUNCSEL: Quad_SPI_Flash
	# register: FUNCSEL_PS_MIO_6.funcsel_ps_mio_6 = 0x0
	# 0xf8803018[3:0] = 0x0
	write 0xf8803018 0x00000000
	# Config SD1, PS IO 10->FUNCSEL: SD1
	# register: FUNCSEL_PS_MIO_10.funcsel_ps_mio_10 = 10
	# 0xf8803028[3:0] = 10
	write 0xf8803028 0x0000000a
	# Config SD1, PS IO 11->FUNCSEL: SD1
	# register: FUNCSEL_PS_MIO_11.funcsel_ps_mio_11 = 10
	# 0xf880302c[3:0] = 10
	write 0xf880302c 0x0000000a
	# Config SD1, PS IO 12->FUNCSEL: SD1
	# register: FUNCSEL_PS_MIO_12.funcsel_ps_mio_12 = 10
	# 0xf8803030[3:0] = 10
	write 0xf8803030 0x0000000a
	# Config SD1, PS IO 13->FUNCSEL: SD1
	# register: FUNCSEL_PS_MIO_13.funcsel_ps_mio_13 = 10
	# 0xf8803034[3:0] = 10
	write 0xf8803034 0x0000000a
	# Config SD1, PS IO 14->FUNCSEL: SD1
	# register: FUNCSEL_PS_MIO_14.funcsel_ps_mio_14 = 10
	# 0xf8803038[3:0] = 10
	write 0xf8803038 0x0000000a
	# Config SD1, PS IO 15->FUNCSEL: SD1
	# register: FUNCSEL_PS_MIO_15.funcsel_ps_mio_15 = 10
	# 0xf880303c[3:0] = 10
	write 0xf880303c 0x0000000a
	# Config ETH0, PS IO 16->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_16.funcsel_ps_mio_16 = 14
	# 0xf8803040[3:0] = 14
	write 0xf8803040 0x0000000e
	# Config ETH0, PS IO 17->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_17.funcsel_ps_mio_17 = 14
	# 0xf8803044[3:0] = 14
	write 0xf8803044 0x0000000e
	# Config ETH0, PS IO 18->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_18.funcsel_ps_mio_18 = 14
	# 0xf8803048[3:0] = 14
	write 0xf8803048 0x0000000e
	# Config ETH0, PS IO 19->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_19.funcsel_ps_mio_19 = 14
	# 0xf880304c[3:0] = 14
	write 0xf880304c 0x0000000e
	# Config ETH0, PS IO 20->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_20.funcsel_ps_mio_20 = 14
	# 0xf8803050[3:0] = 14
	write 0xf8803050 0x0000000e
	# Config ETH0, PS IO 21->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_21.funcsel_ps_mio_21 = 14
	# 0xf8803054[3:0] = 14
	write 0xf8803054 0x0000000e
	# Config ETH0, PS IO 22->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_22.funcsel_ps_mio_22 = 14
	# 0xf8803058[3:0] = 14
	write 0xf8803058 0x0000000e
	# Config ETH0, PS IO 23->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_23.funcsel_ps_mio_23 = 14
	# 0xf880305c[3:0] = 14
	write 0xf880305c 0x0000000e
	# Config ETH0, PS IO 24->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_24.funcsel_ps_mio_24 = 14
	# 0xf8803060[3:0] = 14
	write 0xf8803060 0x0000000e
	# Config ETH0, PS IO 25->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_25.funcsel_ps_mio_25 = 14
	# 0xf8803064[3:0] = 14
	write 0xf8803064 0x0000000e
	# Config ETH0, PS IO 26->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_26.funcsel_ps_mio_26 = 14
	# 0xf8803068[3:0] = 14
	write 0xf8803068 0x0000000e
	# Config ETH0, PS IO 27->FUNCSEL: ETH0
	# register: FUNCSEL_PS_MIO_27.funcsel_ps_mio_27 = 14
	# 0xf880306c[3:0] = 14
	write 0xf880306c 0x0000000e
	# Config UART1, PS IO 48->FUNCSEL: UART1
	# register: FUNCSEL_PS_MIO_48.funcsel_ps_mio_48 = 3
	# 0xf88030c0[3:0] = 3
	write 0xf88030c0 0x00000003
	# Config UART1, PS IO 49->FUNCSEL: UART1
	# register: FUNCSEL_PS_MIO_49.funcsel_ps_mio_49 = 3
	# 0xf88030c4[3:0] = 3
	write 0xf88030c4 0x00000003
	# Config I2C0, PS IO 50->FUNCSEL: I2C0
	# register: FUNCSEL_PS_MIO_50.funcsel_ps_mio_50 = 0
	# 0xf88030c8[3:0] = 0
	write 0xf88030c8 0x00000000
	# Config I2C0, PS IO 51->FUNCSEL: I2C0
	# register: FUNCSEL_PS_MIO_51.funcsel_ps_mio_51 = 0
	# 0xf88030cc[3:0] = 0
	write 0xf88030cc 0x00000000
	# Config qspi_ss0_n, PS IO 1->speed: fast
	# register: PARA0_PS_MIO_1.speed = 0x7
	# 0xf8803808[2:0] = 0x7
	# Config qspi_ss0_n, PS IO 1->PullType: pullup 25k
	# register: PARA0_PS_MIO_1.PullType = 0x8
	# 0xf8803808[31:28] = 0x8
	write 0xf8803808 0x80000007
	# Config qspi_ss0_n, PS IO 1->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_1.mc1_ensrc = 0x06
	# 0xf880380c[15:8] = 0x06
	# Config qspi_ss0_n, PS IO 1->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_1.mc1_ensnk = 0x1E
	# 0xf880380c[23:16] = 0x1E
	# Config v, PS IO 1->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_1.mc1_i_mode = 0x2
	# 0xf880380c[1:0] = 0x2
	write 0xf880380c 0x001e0602
	# Config qspi_dq0, PS IO 2->speed: fast
	# register: PARA0_PS_MIO_2.speed = 0x7
	# 0xf8803810[2:0] = 0x7
	# Config qspi_dq0, PS IO 2->PullType: pullup 25k
	# register: PARA0_PS_MIO_2.PullType = 0x8
	# 0xf8803810[31:28] = 0x8
	write 0xf8803810 0x80000007
	# Config qspi_dq0, PS IO 2->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_2.mc1_ensrc = 0x06
	# 0xf8803814[15:8] = 0x06
	# Config qspi_dq0, PS IO 2->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_2.mc1_ensnk = 0x1E
	# 0xf8803814[23:16] = 0x1E
	# Config v, PS IO 2->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_2.mc1_i_mode = 0x2
	# 0xf8803814[1:0] = 0x2
	write 0xf8803814 0x001e0602
	# Config qspi_dq1, PS IO 3->speed: fast
	# register: PARA0_PS_MIO_3.speed = 0x7
	# 0xf8803818[2:0] = 0x7
	# Config qspi_dq1, PS IO 3->PullType: pullup 25k
	# register: PARA0_PS_MIO_3.PullType = 0x8
	# 0xf8803818[31:28] = 0x8
	write 0xf8803818 0x80000007
	# Config qspi_dq1, PS IO 3->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_3.mc1_ensrc = 0x06
	# 0xf880381c[15:8] = 0x06
	# Config qspi_dq1, PS IO 3->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_3.mc1_ensnk = 0x1E
	# 0xf880381c[23:16] = 0x1E
	# Config v, PS IO 3->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_3.mc1_i_mode = 0x2
	# 0xf880381c[1:0] = 0x2
	write 0xf880381c 0x001e0602
	# Config qspi_dq2, PS IO 4->speed: fast
	# register: PARA0_PS_MIO_4.speed = 0x7
	# 0xf8803820[2:0] = 0x7
	# Config qspi_dq2, PS IO 4->PullType: pullup 25k
	# register: PARA0_PS_MIO_4.PullType = 0x8
	# 0xf8803820[31:28] = 0x8
	write 0xf8803820 0x80000007
	# Config qspi_dq2, PS IO 4->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_4.mc1_ensrc = 0x06
	# 0xf8803824[15:8] = 0x06
	# Config qspi_dq2, PS IO 4->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_4.mc1_ensnk = 0x1E
	# 0xf8803824[23:16] = 0x1E
	# Config v, PS IO 4->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_4.mc1_i_mode = 0x2
	# 0xf8803824[1:0] = 0x2
	write 0xf8803824 0x001e0602
	# Config qspi_dq3, PS IO 5->speed: fast
	# register: PARA0_PS_MIO_5.speed = 0x7
	# 0xf8803828[2:0] = 0x7
	# Config qspi_dq3, PS IO 5->PullType: pullup 25k
	# register: PARA0_PS_MIO_5.PullType = 0x8
	# 0xf8803828[31:28] = 0x8
	write 0xf8803828 0x80000007
	# Config qspi_dq3, PS IO 5->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_5.mc1_ensrc = 0x06
	# 0xf880382c[15:8] = 0x06
	# Config qspi_dq3, PS IO 5->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_5.mc1_ensnk = 0x1E
	# 0xf880382c[23:16] = 0x1E
	# Config v, PS IO 5->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_5.mc1_i_mode = 0x2
	# 0xf880382c[1:0] = 0x2
	write 0xf880382c 0x001e0602
	# Config qspi_clk, PS IO 6->speed: fast
	# register: PARA0_PS_MIO_6.speed = 0x7
	# 0xf8803830[2:0] = 0x7
	# Config qspi_clk, PS IO 6->PullType: pullup 25k
	# register: PARA0_PS_MIO_6.PullType = 0x8
	# 0xf8803830[31:28] = 0x8
	write 0xf8803830 0x80000007
	# Config qspi_clk, PS IO 6->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_6.mc1_ensrc = 0x06
	# 0xf8803834[15:8] = 0x06
	# Config qspi_clk, PS IO 6->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_6.mc1_ensnk = 0x1E
	# 0xf8803834[23:16] = 0x1E
	# Config v, PS IO 6->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_6.mc1_i_mode = 0x2
	# 0xf8803834[1:0] = 0x2
	write 0xf8803834 0x001e0602
	# Config SD1_d0, PS IO 10->speed: fast
	# register: PARA0_PS_MIO_10.speed = 0x7
	# 0xf8803850[2:0] = 0x7
	# Config SD1_d0, PS IO 10->PullType: pullup 25k
	# register: PARA0_PS_MIO_10.PullType = 0x8
	# 0xf8803850[31:28] = 0x8
	write 0xf8803850 0x80000007
	# Config SD1_d0, PS IO 10->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_10.mc1_ensrc = 0x06
	# 0xf8803854[15:8] = 0x06
	# Config SD1_d0, PS IO 10->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_10.mc1_ensnk = 0x1E
	# 0xf8803854[23:16] = 0x1E
	# Config v, PS IO 10->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_10.mc1_i_mode = 0x2
	# 0xf8803854[1:0] = 0x2
	write 0xf8803854 0x001e0602
	# Config SD1_cmd, PS IO 11->speed: fast
	# register: PARA0_PS_MIO_11.speed = 0x7
	# 0xf8803858[2:0] = 0x7
	# Config SD1_cmd, PS IO 11->PullType: pullup 25k
	# register: PARA0_PS_MIO_11.PullType = 0x8
	# 0xf8803858[31:28] = 0x8
	write 0xf8803858 0x80000007
	# Config SD1_cmd, PS IO 11->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_11.mc1_ensrc = 0x06
	# 0xf880385c[15:8] = 0x06
	# Config SD1_cmd, PS IO 11->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_11.mc1_ensnk = 0x1E
	# 0xf880385c[23:16] = 0x1E
	# Config v, PS IO 11->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_11.mc1_i_mode = 0x2
	# 0xf880385c[1:0] = 0x2
	write 0xf880385c 0x001e0602
	# Config SD1_clk, PS IO 12->speed: fast
	# register: PARA0_PS_MIO_12.speed = 0x7
	# 0xf8803860[2:0] = 0x7
	# Config SD1_clk, PS IO 12->PullType: pullup 25k
	# register: PARA0_PS_MIO_12.PullType = 0x8
	# 0xf8803860[31:28] = 0x8
	write 0xf8803860 0x80000007
	# Config SD1_clk, PS IO 12->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_12.mc1_ensrc = 0x06
	# 0xf8803864[15:8] = 0x06
	# Config SD1_clk, PS IO 12->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_12.mc1_ensnk = 0x1E
	# 0xf8803864[23:16] = 0x1E
	# Config v, PS IO 12->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_12.mc1_i_mode = 0x2
	# 0xf8803864[1:0] = 0x2
	write 0xf8803864 0x001e0602
	# Config SD1_d1, PS IO 13->speed: fast
	# register: PARA0_PS_MIO_13.speed = 0x7
	# 0xf8803868[2:0] = 0x7
	# Config SD1_d1, PS IO 13->PullType: pullup 25k
	# register: PARA0_PS_MIO_13.PullType = 0x8
	# 0xf8803868[31:28] = 0x8
	write 0xf8803868 0x80000007
	# Config SD1_d1, PS IO 13->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_13.mc1_ensrc = 0x06
	# 0xf880386c[15:8] = 0x06
	# Config SD1_d1, PS IO 13->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_13.mc1_ensnk = 0x1E
	# 0xf880386c[23:16] = 0x1E
	# Config v, PS IO 13->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_13.mc1_i_mode = 0x2
	# 0xf880386c[1:0] = 0x2
	write 0xf880386c 0x001e0602
	# Config SD1_d2, PS IO 14->speed: fast
	# register: PARA0_PS_MIO_14.speed = 0x7
	# 0xf8803870[2:0] = 0x7
	# Config SD1_d2, PS IO 14->PullType: pullup 25k
	# register: PARA0_PS_MIO_14.PullType = 0x8
	# 0xf8803870[31:28] = 0x8
	write 0xf8803870 0x80000007
	# Config SD1_d2, PS IO 14->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_14.mc1_ensrc = 0x06
	# 0xf8803874[15:8] = 0x06
	# Config SD1_d2, PS IO 14->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_14.mc1_ensnk = 0x1E
	# 0xf8803874[23:16] = 0x1E
	# Config v, PS IO 14->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_14.mc1_i_mode = 0x2
	# 0xf8803874[1:0] = 0x2
	write 0xf8803874 0x001e0602
	# Config SD1_d3, PS IO 15->speed: fast
	# register: PARA0_PS_MIO_15.speed = 0x7
	# 0xf8803878[2:0] = 0x7
	# Config SD1_d3, PS IO 15->PullType: pullup 25k
	# register: PARA0_PS_MIO_15.PullType = 0x8
	# 0xf8803878[31:28] = 0x8
	write 0xf8803878 0x80000007
	# Config SD1_d3, PS IO 15->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_15.mc1_ensrc = 0x06
	# 0xf880387c[15:8] = 0x06
	# Config SD1_d3, PS IO 15->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_15.mc1_ensnk = 0x1E
	# 0xf880387c[23:16] = 0x1E
	# Config v, PS IO 15->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_15.mc1_i_mode = 0x2
	# 0xf880387c[1:0] = 0x2
	write 0xf880387c 0x001e0602
	# Config ETH0_tx_clk, PS IO 16->speed: fast
	# register: PARA0_PS_MIO_16.speed = 0x7
	# 0xf8803880[2:0] = 0x7
	# Config ETH0_tx_clk, PS IO 16->PullType: high Z
	# register: PARA0_PS_MIO_16.PullType = 0xC
	# 0xf8803880[31:28] = 0xC
	# Config v, PS IO 16->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_16.inhys = 0x8
	# 0xf8803880[27:24] = 0x8
	write 0xf8803880 0xc8000007
	# Config ETH0_tx_clk, PS IO 16->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_16.mc1_ensrc = 0x15
	# 0xf8803884[15:8] = 0x15
	# Config ETH0_tx_clk, PS IO 16->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_16.mc1_ensnk = 0x17
	# 0xf8803884[23:16] = 0x17
	# Config v, PS IO 16->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_16.mc1_i_mode = 0x2
	# 0xf8803884[1:0] = 0x2
	write 0xf8803884 0x00171502
	# Config ETH0_txd0, PS IO 17->speed: fast
	# register: PARA0_PS_MIO_17.speed = 0x7
	# 0xf8803888[2:0] = 0x7
	# Config ETH0_txd0, PS IO 17->PullType: high Z
	# register: PARA0_PS_MIO_17.PullType = 0xC
	# 0xf8803888[31:28] = 0xC
	# Config v, PS IO 17->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_17.inhys = 0x8
	# 0xf8803888[27:24] = 0x8
	write 0xf8803888 0xc8000007
	# Config ETH0_txd0, PS IO 17->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_17.mc1_ensrc = 0x15
	# 0xf880388c[15:8] = 0x15
	# Config ETH0_txd0, PS IO 17->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_17.mc1_ensnk = 0x17
	# 0xf880388c[23:16] = 0x17
	# Config v, PS IO 17->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_17.mc1_i_mode = 0x2
	# 0xf880388c[1:0] = 0x2
	write 0xf880388c 0x00171502
	# Config ETH0_txd1, PS IO 18->speed: fast
	# register: PARA0_PS_MIO_18.speed = 0x7
	# 0xf8803890[2:0] = 0x7
	# Config ETH0_txd1, PS IO 18->PullType: high Z
	# register: PARA0_PS_MIO_18.PullType = 0xC
	# 0xf8803890[31:28] = 0xC
	# Config v, PS IO 18->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_18.inhys = 0x8
	# 0xf8803890[27:24] = 0x8
	write 0xf8803890 0xc8000007
	# Config ETH0_txd1, PS IO 18->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_18.mc1_ensrc = 0x15
	# 0xf8803894[15:8] = 0x15
	# Config ETH0_txd1, PS IO 18->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_18.mc1_ensnk = 0x17
	# 0xf8803894[23:16] = 0x17
	# Config v, PS IO 18->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_18.mc1_i_mode = 0x2
	# 0xf8803894[1:0] = 0x2
	write 0xf8803894 0x00171502
	# Config ETH0_txd2, PS IO 19->speed: fast
	# register: PARA0_PS_MIO_19.speed = 0x7
	# 0xf8803898[2:0] = 0x7
	# Config ETH0_txd2, PS IO 19->PullType: high Z
	# register: PARA0_PS_MIO_19.PullType = 0xC
	# 0xf8803898[31:28] = 0xC
	# Config v, PS IO 19->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_19.inhys = 0x8
	# 0xf8803898[27:24] = 0x8
	write 0xf8803898 0xc8000007
	# Config ETH0_txd2, PS IO 19->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_19.mc1_ensrc = 0x15
	# 0xf880389c[15:8] = 0x15
	# Config ETH0_txd2, PS IO 19->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_19.mc1_ensnk = 0x17
	# 0xf880389c[23:16] = 0x17
	# Config v, PS IO 19->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_19.mc1_i_mode = 0x2
	# 0xf880389c[1:0] = 0x2
	write 0xf880389c 0x00171502
	# Config ETH0_txd3, PS IO 20->speed: fast
	# register: PARA0_PS_MIO_20.speed = 0x7
	# 0xf88038a0[2:0] = 0x7
	# Config ETH0_txd3, PS IO 20->PullType: high Z
	# register: PARA0_PS_MIO_20.PullType = 0xC
	# 0xf88038a0[31:28] = 0xC
	# Config v, PS IO 20->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_20.inhys = 0x8
	# 0xf88038a0[27:24] = 0x8
	write 0xf88038a0 0xc8000007
	# Config ETH0_txd3, PS IO 20->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_20.mc1_ensrc = 0x15
	# 0xf88038a4[15:8] = 0x15
	# Config ETH0_txd3, PS IO 20->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_20.mc1_ensnk = 0x17
	# 0xf88038a4[23:16] = 0x17
	# Config v, PS IO 20->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_20.mc1_i_mode = 0x2
	# 0xf88038a4[1:0] = 0x2
	write 0xf88038a4 0x00171502
	# Config ETH0_tx_ctl, PS IO 21->speed: fast
	# register: PARA0_PS_MIO_21.speed = 0x7
	# 0xf88038a8[2:0] = 0x7
	# Config ETH0_tx_ctl, PS IO 21->PullType: high Z
	# register: PARA0_PS_MIO_21.PullType = 0xC
	# 0xf88038a8[31:28] = 0xC
	# Config v, PS IO 21->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_21.inhys = 0x8
	# 0xf88038a8[27:24] = 0x8
	write 0xf88038a8 0xc8000007
	# Config ETH0_tx_ctl, PS IO 21->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_21.mc1_ensrc = 0x15
	# 0xf88038ac[15:8] = 0x15
	# Config ETH0_tx_ctl, PS IO 21->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_21.mc1_ensnk = 0x17
	# 0xf88038ac[23:16] = 0x17
	# Config v, PS IO 21->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_21.mc1_i_mode = 0x2
	# 0xf88038ac[1:0] = 0x2
	write 0xf88038ac 0x00171502
	# Config ETH0_rx_clk, PS IO 22->speed: fast
	# register: PARA0_PS_MIO_22.speed = 0x7
	# 0xf88038b0[2:0] = 0x7
	# Config ETH0_rx_clk, PS IO 22->PullType: pullup 25k
	# register: PARA0_PS_MIO_22.PullType = 0x8
	# 0xf88038b0[31:28] = 0x8
	# Config v, PS IO 22->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_22.inhys = 0x8
	# 0xf88038b0[27:24] = 0x8
	# Config v, PS IO 22->slewrate: LVCMOS 1.8V
	# register: PARA0_PS_MIO_22.slewrate = 0x0
	# 0xf88038b0[23:4] = 0x0
	write 0xf88038b0 0x88000007
	# Config ETH0_rx_clk, PS IO 22->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_22.mc1_ensrc = 0x15
	# 0xf88038b4[15:8] = 0x15
	# Config ETH0_rx_clk, PS IO 22->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_22.mc1_ensnk = 0x17
	# 0xf88038b4[23:16] = 0x17
	# Config v, PS IO 22->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_22.mc1_i_mode = 0x2
	# 0xf88038b4[1:0] = 0x2
	write 0xf88038b4 0x00171502
	# Config ETH0_rxd0, PS IO 23->speed: fast
	# register: PARA0_PS_MIO_23.speed = 0x7
	# 0xf88038b8[2:0] = 0x7
	# Config ETH0_rxd0, PS IO 23->PullType: pullup 25k
	# register: PARA0_PS_MIO_23.PullType = 0x8
	# 0xf88038b8[31:28] = 0x8
	# Config v, PS IO 23->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_23.inhys = 0x8
	# 0xf88038b8[27:24] = 0x8
	# Config v, PS IO 23->slewrate: LVCMOS 1.8V
	# register: PARA0_PS_MIO_23.slewrate = 0x0
	# 0xf88038b8[23:4] = 0x0
	write 0xf88038b8 0x88000007
	# Config ETH0_rxd0, PS IO 23->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_23.mc1_ensrc = 0x15
	# 0xf88038bc[15:8] = 0x15
	# Config ETH0_rxd0, PS IO 23->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_23.mc1_ensnk = 0x17
	# 0xf88038bc[23:16] = 0x17
	# Config v, PS IO 23->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_23.mc1_i_mode = 0x2
	# 0xf88038bc[1:0] = 0x2
	write 0xf88038bc 0x00171502
	# Config ETH0_rxd1, PS IO 24->speed: fast
	# register: PARA0_PS_MIO_24.speed = 0x7
	# 0xf88038c0[2:0] = 0x7
	# Config ETH0_rxd1, PS IO 24->PullType: pullup 25k
	# register: PARA0_PS_MIO_24.PullType = 0x8
	# 0xf88038c0[31:28] = 0x8
	# Config v, PS IO 24->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_24.inhys = 0x8
	# 0xf88038c0[27:24] = 0x8
	# Config v, PS IO 24->slewrate: LVCMOS 1.8V
	# register: PARA0_PS_MIO_24.slewrate = 0x0
	# 0xf88038c0[23:4] = 0x0
	write 0xf88038c0 0x88000007
	# Config ETH0_rxd1, PS IO 24->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_24.mc1_ensrc = 0x15
	# 0xf88038c4[15:8] = 0x15
	# Config ETH0_rxd1, PS IO 24->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_24.mc1_ensnk = 0x17
	# 0xf88038c4[23:16] = 0x17
	# Config v, PS IO 24->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_24.mc1_i_mode = 0x2
	# 0xf88038c4[1:0] = 0x2
	write 0xf88038c4 0x00171502
	# Config ETH0_rxd2, PS IO 25->speed: fast
	# register: PARA0_PS_MIO_25.speed = 0x7
	# 0xf88038c8[2:0] = 0x7
	# Config ETH0_rxd2, PS IO 25->PullType: pullup 25k
	# register: PARA0_PS_MIO_25.PullType = 0x8
	# 0xf88038c8[31:28] = 0x8
	# Config v, PS IO 25->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_25.inhys = 0x8
	# 0xf88038c8[27:24] = 0x8
	# Config v, PS IO 25->slewrate: LVCMOS 1.8V
	# register: PARA0_PS_MIO_25.slewrate = 0x0
	# 0xf88038c8[23:4] = 0x0
	write 0xf88038c8 0x88000007
	# Config ETH0_rxd2, PS IO 25->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_25.mc1_ensrc = 0x15
	# 0xf88038cc[15:8] = 0x15
	# Config ETH0_rxd2, PS IO 25->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_25.mc1_ensnk = 0x17
	# 0xf88038cc[23:16] = 0x17
	# Config v, PS IO 25->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_25.mc1_i_mode = 0x2
	# 0xf88038cc[1:0] = 0x2
	write 0xf88038cc 0x00171502
	# Config ETH0_rxd3, PS IO 26->speed: fast
	# register: PARA0_PS_MIO_26.speed = 0x7
	# 0xf88038d0[2:0] = 0x7
	# Config ETH0_rxd3, PS IO 26->PullType: pullup 25k
	# register: PARA0_PS_MIO_26.PullType = 0x8
	# 0xf88038d0[31:28] = 0x8
	# Config v, PS IO 26->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_26.inhys = 0x8
	# 0xf88038d0[27:24] = 0x8
	# Config v, PS IO 26->slewrate: LVCMOS 1.8V
	# register: PARA0_PS_MIO_26.slewrate = 0x0
	# 0xf88038d0[23:4] = 0x0
	write 0xf88038d0 0x88000007
	# Config ETH0_rxd3, PS IO 26->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_26.mc1_ensrc = 0x15
	# 0xf88038d4[15:8] = 0x15
	# Config ETH0_rxd3, PS IO 26->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_26.mc1_ensnk = 0x17
	# 0xf88038d4[23:16] = 0x17
	# Config v, PS IO 26->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_26.mc1_i_mode = 0x2
	# 0xf88038d4[1:0] = 0x2
	write 0xf88038d4 0x00171502
	# Config ETH0_rx_ctl, PS IO 27->speed: fast
	# register: PARA0_PS_MIO_27.speed = 0x7
	# 0xf88038d8[2:0] = 0x7
	# Config ETH0_rx_ctl, PS IO 27->PullType: pullup 25k
	# register: PARA0_PS_MIO_27.PullType = 0x8
	# 0xf88038d8[31:28] = 0x8
	# Config v, PS IO 27->inhys: LVCMOS 1.8V
	# register: PARA0_PS_MIO_27.inhys = 0x8
	# 0xf88038d8[27:24] = 0x8
	# Config v, PS IO 27->slewrate: LVCMOS 1.8V
	# register: PARA0_PS_MIO_27.slewrate = 0x0
	# 0xf88038d8[23:4] = 0x0
	write 0xf88038d8 0x88000007
	# Config ETH0_rx_ctl, PS IO 27->Single-ended pull up Drive Strength: 16
	# register: PARA1_PS_MIO_27.mc1_ensrc = 0x15
	# 0xf88038dc[15:8] = 0x15
	# Config ETH0_rx_ctl, PS IO 27->Single-ended pull down Drive Strength: 16
	# register: PARA1_PS_MIO_27.mc1_ensnk = 0x17
	# 0xf88038dc[23:16] = 0x17
	# Config v, PS IO 27->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_27.mc1_i_mode = 0x2
	# 0xf88038dc[1:0] = 0x2
	write 0xf88038dc 0x00171502
	# Config UART1_tx, PS IO 48->speed: slow
	# register: PARA0_PS_MIO_48.speed = 0x0
	# 0xf8803980[2:0] = 0x0
	# Config UART1_tx, PS IO 48->PullType: pullup 25k
	# register: PARA0_PS_MIO_48.PullType = 0x8
	# 0xf8803980[31:28] = 0x8
	write 0xf8803980 0x80000000
	# Config UART1_tx, PS IO 48->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_48.mc1_ensrc = 0x06
	# 0xf8803984[15:8] = 0x06
	# Config UART1_tx, PS IO 48->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_48.mc1_ensnk = 0x1E
	# 0xf8803984[23:16] = 0x1E
	# Config v, PS IO 48->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_48.mc1_i_mode = 0x2
	# 0xf8803984[1:0] = 0x2
	write 0xf8803984 0x001e0602
	# Config UART1_rx, PS IO 49->speed: slow
	# register: PARA0_PS_MIO_49.speed = 0x0
	# 0xf8803988[2:0] = 0x0
	# Config UART1_rx, PS IO 49->PullType: pullup 25k
	# register: PARA0_PS_MIO_49.PullType = 0x8
	# 0xf8803988[31:28] = 0x8
	write 0xf8803988 0x80000000
	# Config UART1_rx, PS IO 49->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_49.mc1_ensrc = 0x06
	# 0xf880398c[15:8] = 0x06
	# Config UART1_rx, PS IO 49->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_49.mc1_ensnk = 0x1E
	# 0xf880398c[23:16] = 0x1E
	# Config v, PS IO 49->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_49.mc1_i_mode = 0x2
	# 0xf880398c[1:0] = 0x2
	write 0xf880398c 0x001e0602
	# Config I2C0_scl, PS IO 50->speed: slow
	# register: PARA0_PS_MIO_50.speed = 0x0
	# 0xf8803990[2:0] = 0x0
	# Config I2C0_scl, PS IO 50->PullType: pullup 25k
	# register: PARA0_PS_MIO_50.PullType = 0x8
	# 0xf8803990[31:28] = 0x8
	write 0xf8803990 0x80000000
	# Config I2C0_scl, PS IO 50->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_50.mc1_ensrc = 0x06
	# 0xf8803994[15:8] = 0x06
	# Config I2C0_scl, PS IO 50->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_50.mc1_ensnk = 0x1E
	# 0xf8803994[23:16] = 0x1E
	# Config v, PS IO 50->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_50.mc1_i_mode = 0x2
	# 0xf8803994[1:0] = 0x2
	write 0xf8803994 0x001e0602
	# Config I2C0_sda, PS IO 51->speed: slow
	# register: PARA0_PS_MIO_51.speed = 0x0
	# 0xf8803998[2:0] = 0x0
	# Config I2C0_sda, PS IO 51->PullType: pullup 25k
	# register: PARA0_PS_MIO_51.PullType = 0x8
	# 0xf8803998[31:28] = 0x8
	write 0xf8803998 0x80000000
	# Config I2C0_sda, PS IO 51->Single-ended pull up Drive Strength: 8
	# register: PARA1_PS_MIO_51.mc1_ensrc = 0x06
	# 0xf880399c[15:8] = 0x06
	# Config I2C0_sda, PS IO 51->Single-ended pull down Drive Strength: 8
	# register: PARA1_PS_MIO_51.mc1_ensnk = 0x1E
	# 0xf880399c[23:16] = 0x1E
	# Config v, PS IO 51->mc1_i_mode: LVCMOS 1.8V
	# register: PARA1_PS_MIO_51.mc1_i_mode = 0x2
	# 0xf880399c[1:0] = 0x2
	write 0xf880399c 0x001e0602
	# Config I2C0, Select IO: "PS IO 50...51", IO selection: PS IO, as a default value
	# register: EMIOSEL_0.emiosel_0 = 1
	# 0xF8803400[0:0] = 1
	mask_write 0xF8803400 0x00000001 0x00000001

	# Config SD1, Select IO: "PS IO 10...15", IO selection: PS IO, as a default value
	# register: EMIOSEL_12.emiosel_12 = 1
	# 0xF8803430[0:0] = 1
	mask_write 0xF8803430 0x00000001 0x00000001

	# Config SPI0, Select IO: "PL IO", IO selection: PS IO, as a default value
	# register: EMIOSEL_9.emiosel_9 = 1
	# 0xF8803424[0:0] = 1
	mask_write 0xF8803424 0x00000001 0x00000001

	# Config SPI0_Dot_IO, Select IO: "PL IO", IO selection: PL IO
	# register: EMIOSEL_9.emiosel_9 = 0x0
	# 0xF8803424[0:0] = 0x0
	mask_write 0xF8803424 0x00000001 0x00000000

	# Config SPI1, Select IO: "PL IO", IO selection: PS IO, as a default value
	# register: EMIOSEL_10.emiosel_10 = 1
	# 0xF8803428[0:0] = 1
	mask_write 0xF8803428 0x00000001 0x00000001

	# Config SPI1_Dot_IO, Select IO: "PL IO", IO selection: PL IO
	# register: EMIOSEL_10.emiosel_10 = 0x0
	# 0xF8803428[0:0] = 0x0
	mask_write 0xF8803428 0x00000001 0x00000000

	# Config Timer0, Select IO: "PL IO", IO selection: PS IO, as a default value
	# register: EMIOSEL_6.emiosel_6 = 1
	# 0xF8803418[0:0] = 1
	mask_write 0xF8803418 0x00000001 0x00000001

	# Config Timer0_Dot_IO, Select IO: "PL IO", IO selection: PL IO
	# register: EMIOSEL_6.emiosel_6 = 0x0
	# 0xF8803418[0:0] = 0x0
	mask_write 0xF8803418 0x00000001 0x00000000

	# Config UART1, Select IO: "PS IO 48...49", IO selection: PS IO, as a default value
	# register: EMIOSEL_5.emiosel_5 = 1
	# 0xF8803414[0:0] = 1
	mask_write 0xF8803414 0x00000001 0x00000001

}

# (2) config clock
proc config_clock { } {
	# Config clock source, cpu clock source :  cpu PLL
	# register: CLK_SEL.slow_sel = 1
	# 0xF8801040[4:4] = 1
	mask_write 0xF8801040 0x00000010 0x00000010

	# Config CRG_EN, cpu 4x div1: 4:2:1
	# register: CPU4X_DIV1_PARA.cpu4x_div1_para = 0xffffff
	# 0xF8801010[23:0] = 0xffffff
	mask_write 0xF8801010 0x00ffffff 0x00ffffff

	# Config CRG_EN, cpu 4x div2: 4:2:1
	# register: CPU4X_DIV2_PARA.cpu4x_div2_para = 0x555555
	# 0xF8801014[23:0] = 0x555555
	mask_write 0xF8801014 0x00ffffff 0x00555555

	# Config CRG_EN, cpu 4x div4: 4:2:1
	# register: CPU4X_DIV4_PARA.cpu4x_div4_para = 0x111111
	# 0xF8801018[23:0] = 0x111111
	mask_write 0xF8801018 0x00ffffff 0x00111111

	# Config clock source, cpu clock ratio, 0:421; 1:621
	# register: CLK_SEL.cpu6x4x_sel = 0x0
	# 0xF8801040[0:0] = 0x0
	mask_write 0xF8801040 0x00000001 0x00000000

	# Config clock source, rpu core clock source, 0: cpu4x, 1:cpu2x
	# register: CLK_SEL.rpu4x2x_sel = 0x0
	# 0xF8801040[5:5] = 0x0
	mask_write 0xF8801040 0x00000020 0x00000000

	# Config CPUPLL, cpu pll reset
	# register: CPUPLL_CTRL1.ctrl1_cpupll = 1
	# 0xF8801104[9:9] = 1
	mask_write 0xF8801104 0x00000200 0x00000200

	# Config CPUPLL, CPU N: 96, mc1_fbk_div: 95
	# register: CPUPLL_CTRL9.ctrl9_cpupll = 0x0000005f
	# 0xF8801124[6:0] = 0x0000005f
	mask_write 0xF8801124 0x0000007f 0x0000005f

	# Config CPUPLL, mc1_kvco_sel: 0
	# register: CPUPLL_CTRL9.ctrl9_cpupll = 0x00000000
	# 0xF8801124[13:12] = 0x00000000
	mask_write 0xF8801124 0x00003000 0x00000000

	# Config CPUPLL, mc1_gm_prog: 1
	# register: CPUPLL_CTRL9.ctrl9_cpupll = 0x00000001
	# 0xF8801124[26:24] = 0x00000001
	mask_write 0xF8801124 0x07000000 0x01000000

	# Config CPUPLL, CPU M: 2, mc1_ref_div: 1
	# register: CPUPLL_CTRL8.ctrl8_cpupll = 0x00000001
	# 0xF8801120[6:0] = 0x00000001
	mask_write 0xF8801120 0x0000007f 0x00000001

	# Config CPUPLL, mc1_icp_sel: 10
	# register: CPUPLL_CTRL8.ctrl8_cpupll = 0x0000000a
	# 0xF8801120[20:16] = 0x0000000a
	mask_write 0xF8801120 0x001f0000 0x000a0000

	# Config CPUPLL, mc1_lpf_cap: 2
	# register: CPUPLL_CTRL8.ctrl8_cpupll = 0x00000002
	# 0xF8801120[27:26] = 0x00000002
	mask_write 0xF8801120 0x0c000000 0x08000000

	# Config CPUPLL, mc1_lpf_res: 4
	# register: CPUPLL_CTRL8.ctrl8_cpupll = 0x00000004
	# 0xF8801120[30:28] = 0x00000004
	mask_write 0xF8801120 0x70000000 0x40000000

	# Config CPUPLL, CPU C: 2, mc1_divc1: 1
	# register: CPUPLL_CTRL19.ctrl19_cpupll = 0x00000001
	# 0xF880114C[30:24] = 0x00000001
	mask_write 0xF880114C 0x7f000000 0x01000000

	# Config CPUPLL, CPU C: 2, mc1_duty1: 1
	# register: CPUPLL_CTRL19.ctrl19_cpupll = 0x00000001
	# 0xF880114C[6:0] = 0x00000001
	mask_write 0xF880114C 0x0000007f 0x00000001

	# Config CPUPLL, CPU C: 2, mc1_divc0: 1
	# register: CPUPLL_CTRL18.ctrl18_cpupll = 0x00000001
	# 0xF8801148[30:24] = 0x00000001
	mask_write 0xF8801148 0x7f000000 0x01000000

	# Config CPUPLL, CPU C: 2, mc1_duty0: 1
	# register: CPUPLL_CTRL18.ctrl18_cpupll = 0x00000001
	# 0xF8801148[6:0] = 0x00000001
	mask_write 0xF8801148 0x0000007f 0x00000001

	# Config CPUPLL, cpu pll release
	# register: CPUPLL_CTRL1.ctrl1_cpupll = 0
	# 0xF8801104[9:9] = 0
	mask_write 0xF8801104 0x00000200 0x00000000

	# Config IOPLL, io pll reset
	# register: IOPLL_CTRL1.ctrl1_iopll = 1
	# 0xF8801204[9:9] = 1
	mask_write 0xF8801204 0x00000200 0x00000200

	# Config IOPLL, IO N: 120, mc1_fbk_div: 119
	# register: IOPLL_CTRL9.ctrl9_iopll = 0x00000077
	# 0xF8801224[6:0] = 0x00000077
	mask_write 0xF8801224 0x0000007f 0x00000077

	# Config IOPLL, mc1_kvco_sel: 0
	# register: IOPLL_CTRL9.ctrl9_iopll = 0x00000000
	# 0xF8801224[13:12] = 0x00000000
	mask_write 0xF8801224 0x00003000 0x00000000

	# Config IOPLL, mc1_gm_prog: 1
	# register: IOPLL_CTRL9.ctrl9_iopll = 0x00000001
	# 0xF8801224[26:24] = 0x00000001
	mask_write 0xF8801224 0x07000000 0x01000000

	# Config IOPLL, IO M: 2, mc1_ref_div: 1
	# register: IOPLL_CTRL8.ctrl8_iopll = 0x00000001
	# 0xF8801220[6:0] = 0x00000001
	mask_write 0xF8801220 0x0000007f 0x00000001

	# Config IOPLL, mc1_icp_sel: 10
	# register: IOPLL_CTRL8.ctrl8_iopll = 0x0000000a
	# 0xF8801220[20:16] = 0x0000000a
	mask_write 0xF8801220 0x001f0000 0x000a0000

	# Config IOPLL, mc1_lpf_cap: 2
	# register: IOPLL_CTRL8.ctrl8_iopll = 0x00000002
	# 0xF8801220[27:26] = 0x00000002
	mask_write 0xF8801220 0x0c000000 0x08000000

	# Config IOPLL, mc1_lpf_res: 4
	# register: IOPLL_CTRL8.ctrl8_iopll = 0x00000004
	# 0xF8801220[30:28] = 0x00000004
	mask_write 0xF8801220 0x70000000 0x40000000

	# Config IOPLL, IO1000 C: 2, mc1_divc0: 1
	# register: IOPLL_CTRL18.ctrl18_iopll = 0x00000001
	# 0xF8801248[30:24] = 0x00000001
	mask_write 0xF8801248 0x7f000000 0x01000000

	# Config IOPLL, IO1000 C: 2, mc1_duty0: 1
	# register: IOPLL_CTRL18.ctrl18_iopll = 0x00000001
	# 0xF8801248[6:0] = 0x00000001
	mask_write 0xF8801248 0x0000007f 0x00000001

	# Config IOPLL, IO400 C: 5, mc1_divc1: 4
	# register: IOPLL_CTRL19.ctrl19_iopll = 0x00000004
	# 0xF880124c[30:24] = 0x00000004
	mask_write 0xF880124c 0x7f000000 0x04000000

	# Config IOPLL, IO400 C: 5, mc1_duty1: 3
	# register: IOPLL_CTRL19.ctrl19_iopll = 0x00000003
	# 0xF880124c[6:0] = 0x00000003
	mask_write 0xF880124c 0x0000007f 0x00000003

	# Config IOPLL, IO25 C: 80, mc1_divc2: 79
	# register: IOPLL_CTRL20.ctrl20_iopll = 0x0000004f
	# 0xF8801250[30:24] = 0x0000004f
	mask_write 0xF8801250 0x7f000000 0x4f000000

	# Config IOPLL, IO25 C: 80, mc1_duty2: 40
	# register: IOPLL_CTRL20.ctrl20_iopll = 0x00000028
	# 0xF8801250[6:0] = 0x00000028
	mask_write 0xF8801250 0x0000007f 0x00000028

	# Config IOPLL, IO80 C: 25, mc1_divc3: 24
	# register: IOPLL_CTRL21.ctrl21_iopll = 0x00000018
	# 0xF8801254[30:24] = 0x00000018
	mask_write 0xF8801254 0x7f000000 0x18000000

	# Config IOPLL, IO80 C: 25, mc1_duty3: 13
	# register: IOPLL_CTRL21.ctrl21_iopll = 0x0000000d
	# 0xF8801254[6:0] = 0x0000000d
	mask_write 0xF8801254 0x0000007f 0x0000000d

	# Config p2f_clk0, system div para for fclk0: 8, based on IO400
	# register: FCLK_CNT_DIV.div_fclk0 = 0x00000007
	# 0xF880103C[5:0] = 0x00000007
	mask_write 0xF880103C 0x0000003f 0x00000007

	# Config p2f_clk1, system div para for fclk1: 3, based on IO400
	# register: FCLK_CNT_DIV.div_fclk1 = 0x00000002
	# 0xF880103C[13:8] = 0x00000002
	mask_write 0xF880103C 0x00003f00 0x00000200

	# Config p2f_clk2, system div para for fclk2: 20, based on IO400
	# register: FCLK_CNT_DIV.div_fclk2 = 0x00000013
	# 0xF880103C[21:16] = 0x00000013
	mask_write 0xF880103C 0x003f0000 0x00130000

	# Config p2f_clk3, system div para for fclk3: 10, based on IO400
	# register: FCLK_CNT_DIV.div_fclk3 = 0x00000009
	# 0xF880103C[29:24] = 0x00000009
	mask_write 0xF880103C 0x3f000000 0x09000000

	# Config QSPI IP Clock, system div para for qspi:10,Clock source IO_1000
	# register: IO1000_CNT_DIV.div_qspi = 0x00000009
	# 0xF8801030[5:0] = 0x00000009
	mask_write 0xF8801030 0x0000003f 0x00000009

	# Config SDIO IP Clock, system div para for sdio:1, clock source: IO_400
	# register: IO1000_CNT_DIV.div_sdio = 0x00000000
	# 0xF8801030[29:24] = 0x00000000
	mask_write 0xF8801030 0x3f000000 0x00000000

	# Config SPI IP clock, system div para for spi:7,Clock source IO_1000
	# register: IO1000_CNT_DIV.div_spi = 0x00000006
	# 0xF8801030[13:8] = 0x00000006
	mask_write 0xF8801030 0x00003f00 0x00000600

	# Config UART IP clock, set uart clock divider. Clock source IO_400
	# register: IO400_DIV8_PARA.io400_div8_para = 0x01010101
	# 0xF8801028[31:0] = 0x01010101
	mask_write 0xF8801028 0xffffffff 0x01010101

	# Config IOPLL, io pll release
	# register: IOPLL_CTRL1.ctrl1_iopll = 0
	# 0xF8801204[9:9] = 0
	mask_write 0xF8801204 0x00000200 0x00000000

	# Config CPUPLL, CPU PLL WaitLock
	# register: CPUPLL_STATE0.state0_cpupll = 1
	# 0xF8801180[0:0] = 1
	mask_poll 0xF8801180 0x00000001 0x00000001

	# Config IOPLL, IO PLL WaitLock
	# register: IOPLL_STATE0.state0_iopll = 1
	# 0xF8801280[0:0] = 1
	mask_poll 0xF8801280 0x00000001 0x00000001

	# Config clock source, cpu clock source : PLL CLK, pll enable
	# register: CLK_SEL.slow_sel = 0
	# 0xF8801040[4:4] = 0
	mask_write 0xF8801040 0x00000010 0x00000000

}

# (3) config ps_pl
proc config_ps_pl { } {
	# Config PLS_PROT, gp normal acess to pl
	# register: PLS_PROT.gp_proten = 0x0
	# 0xF8800080[1:1] = 0x0
	mask_write 0xF8800080 0x00000002 0x00000000

	# Config CRG_SRST, Slave_AXI_HP0_Interface: reset release
	# register: SRST_CTRL2.nic_hp0_srst_n = 0x1
	# 0xF8801078[0:0] = 0x1
	mask_write 0xF8801078 0x00000001 0x00000001

	# Config HP_WIDTH, Slave_AXI_HP0_DATA_WIDTH: 64 bit
	# register: CFG_HP_WIDTH.wmode_hp0 = 0x0
	# 0xF8800084[0:0] = 0x0
	mask_write 0xF8800084 0x00000001 0x00000000

}

# (4) config ddr
proc config_ddr { } {
	
	# Config DDRC BANK0_GLUE0, Set OE_MD0, 0x2: always off, 0x0:dynamic
	# register: DQSGRP_OE_MD0.oe_md0 = 0x0
	# 0xF842801C[31:0] = 0x0
	mask_write 0xF842801C 0xffffffff 0x00000000

	# Config DDRC BANK0_GLUE0, Set OE_MD1, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD1.oe_md1 = 0x0
	# 0xF8428020[15:0] = 0x0
	mask_write 0xF8428020 0x0000ffff 0x00000000

	# Config DDRC BANK0_GLUE0, Set TE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_TE_MD0.te_md0 = 0x0
	# 0xF8428024[30:28] = 0x0
	mask_write 0xF8428024 0x70000000 0x00000000

	# Config DDRC BANK0_GLUE0, Set PDR_MD0, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD0.pdr_md0 = 0x0
	# 0xF842802C[31:0] = 0x0
	mask_write 0xF842802C 0xffffffff 0x00000000

	# Config DDRC BANK0_GLUE0, Set PDR_MD1, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD1.pdr_md1 = 0x0
	# 0xF8428030[15:0] = 0x0
	mask_write 0xF8428030 0x0000ffff 0x00000000

	# Config DDRC BANK0_GLUE1, Set OE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD0.oe_md0 = 0x0
	# 0xF842901C[31:0] = 0x0
	mask_write 0xF842901C 0xffffffff 0x00000000

	# Config DDRC BANK0_GLUE1, Set OE_MD1, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD1.oe_md1 = 0x0
	# 0xF8429020[15:0] = 0x0
	mask_write 0xF8429020 0x0000ffff 0x00000000

	# Config DDRC BANK0_GLUE1, Set TE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_TE_MD0.te_md0 = 0x0
	# 0xF8429024[30:28] = 0x0
	mask_write 0xF8429024 0x70000000 0x00000000

	# Config DDRC BANK0_GLUE1, Set PDR_MD0, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD0.pdr_md0 = 0x0
	# 0xF842902C[31:0] = 0x0
	mask_write 0xF842902C 0xffffffff 0x00000000

	# Config DDRC BANK0_GLUE1, Set PDR_MD1, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD1.pdr_md1 = 0x0
	# 0xF8429030[15:0] = 0x0
	mask_write 0xF8429030 0x0000ffff 0x00000000

	# Config DDRC BANK0_GLUE2, Set OE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD0.oe_md0 = 0x0
	# 0xF842a01C[31:0] = 0x0
	mask_write 0xF842a01C 0xffffffff 0x00000000

	# Config DDRC BANK0_GLUE2, Set OE_MD1, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD1.oe_md1 = 0x0
	# 0xF842a020[15:0] = 0x0
	mask_write 0xF842a020 0x0000ffff 0x00000000

	# Config DDRC BANK0_GLUE2, Set TE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_TE_MD0.te_md0 = 0x0
	# 0xF842a024[30:28] = 0x0
	mask_write 0xF842a024 0x70000000 0x00000000

	# Config DDRC BANK0_GLUE2, Set PDR_MD0, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD0.pdr_md0 = 0x0
	# 0xF842a02C[31:0] = 0x0
	mask_write 0xF842a02C 0xffffffff 0x00000000

	# Config DDRC BANK0_GLUE2, Set PDR_MD1, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD1.pdr_md1 = 0x0
	# 0xF842a030[15:0] = 0x0
	mask_write 0xF842a030 0x0000ffff 0x00000000

	# Config DDRC BANK0_GLUE3, Set OE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD0.oe_md0 = 0x0
	# 0xF842b01C[31:0] = 0x0
	mask_write 0xF842b01C 0xffffffff 0x00000000

	# Config DDRC BANK0_GLUE3, Set OE_MD1, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD1.oe_md1 = 0x0
	# 0xF842b020[15:0] = 0x0
	mask_write 0xF842b020 0x0000ffff 0x00000000

	# Config DDRC BANK0_GLUE3, Set TE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_TE_MD0.te_md0 = 0x0
	# 0xF842b024[30:28] = 0x0
	mask_write 0xF842b024 0x70000000 0x00000000

	# Config DDRC BANK0_GLUE3, Set PDR_MD0, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD0.pdr_md0 = 0x0
	# 0xF842b02C[31:0] = 0x0
	mask_write 0xF842b02C 0xffffffff 0x00000000

	# Config DDRC BANK0_GLUE3, Set PDR_MD1, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD1.pdr_md1 = 0x0
	# 0xF842b030[15:0] = 0x0
	mask_write 0xF842b030 0x0000ffff 0x00000000

	# Config DDRC BANK1_GLUE0, Set OE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD0.oe_md0 = 0x0
	# 0xF842c01C[31:0] = 0x0
	mask_write 0xF842c01C 0xffffffff 0x00000000

	# Config DDRC BANK1_GLUE0, Set OE_MD1, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD1.oe_md1 = 0x0
	# 0xF842c020[15:0] = 0x0
	mask_write 0xF842c020 0x0000ffff 0x00000000

	# Config DDRC BANK1_GLUE0, Set TE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_TE_MD0.te_md0 = 0x0
	# 0xF842c024[30:28] = 0x0
	mask_write 0xF842c024 0x70000000 0x00000000

	# Config DDRC BANK1_GLUE0, Set PDR_MD0, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD0.pdr_md0 = 0x0
	# 0xF842c02C[31:0] = 0x0
	mask_write 0xF842c02C 0xffffffff 0x00000000

	# Config DDRC BANK1_GLUE0, Set PDR_MD1, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD1.pdr_md1 = 0x0
	# 0xF842c030[15:0] = 0x0
	mask_write 0xF842c030 0x0000ffff 0x00000000

	# Config DDRC BANK1_GLUE1, Set OE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD0.oe_md0 = 0x0
	# 0xF842d01C[31:0] = 0x0
	mask_write 0xF842d01C 0xffffffff 0x00000000

	# Config DDRC BANK1_GLUE1, Set OE_MD1, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD1.oe_md1 = 0x0
	# 0xF842d020[15:0] = 0x0
	mask_write 0xF842d020 0x0000ffff 0x00000000

	# Config DDRC BANK1_GLUE1, Set TE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_TE_MD0.te_md0 = 0x0
	# 0xF842d024[30:28] = 0x0
	mask_write 0xF842d024 0x70000000 0x00000000

	# Config DDRC BANK1_GLUE1, Set PDR_MD0, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD0.pdr_md0 = 0x0
	# 0xF842d02C[31:0] = 0x0
	mask_write 0xF842d02C 0xffffffff 0x00000000

	# Config DDRC BANK1_GLUE1, Set PDR_MD1, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD1.pdr_md1 = 0x0
	# 0xF842d030[15:0] = 0x0
	mask_write 0xF842d030 0x0000ffff 0x00000000

	# Config DDRC BANK1_GLUE2, Set OE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD0.oe_md0 = 0x0
	# 0xF842e01C[31:0] = 0x0
	mask_write 0xF842e01C 0xffffffff 0x00000000

	# Config DDRC BANK1_GLUE2, Set OE_MD1, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD1.oe_md1 = 0x0
	# 0xF842e020[15:0] = 0x0
	mask_write 0xF842e020 0x0000ffff 0x00000000

	# Config DDRC BANK1_GLUE2, Set TE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_TE_MD0.te_md0 = 0x0
	# 0xF842e024[30:28] = 0x0
	mask_write 0xF842e024 0x70000000 0x00000000

	# Config DDRC BANK1_GLUE2, Set PDR_MD0, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD0.pdr_md0 = 0x0
	# 0xF842e02C[31:0] = 0x0
	mask_write 0xF842e02C 0xffffffff 0x00000000

	# Config DDRC BANK1_GLUE2, Set PDR_MD1, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD1.pdr_md1 = 0x0
	# 0xF842e030[15:0] = 0x0
	mask_write 0xF842e030 0x0000ffff 0x00000000

	# Config DDRC BANK1_GLUE3, Set OE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD0.oe_md0 = 0x0
	# 0xF842f01C[31:0] = 0x0
	mask_write 0xF842f01C 0xffffffff 0x00000000

	# Config DDRC BANK1_GLUE3, Set OE_MD1, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_OE_MD1.oe_md1 = 0x0
	# 0xF842f020[15:0] = 0x0
	mask_write 0xF842f020 0x0000ffff 0x00000000

	# Config DDRC BANK1_GLUE3, Set TE_MD0, 0x2: always off, 0x0: dynamic
	# register: DQSGRP_TE_MD0.te_md0 = 0x0
	# 0xF842f024[30:28] = 0x0
	mask_write 0xF842f024 0x70000000 0x00000000

	# Config DDRC BANK1_GLUE3, Set PDR_MD0, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD0.pdr_md0 = 0x0
	# 0xF842f02C[31:0] = 0x0
	mask_write 0xF842f02C 0xffffffff 0x00000000

	# Config DDRC BANK0_GLUE3, Set PDR_MD1, 0x1: always on, 0x0: dynamic
	# register: DQSGRP_PDR_MD1.pdr_md1 = 0x0
	# 0xF842f030[15:0] = 0x0
	mask_write 0xF842f030 0x0000ffff 0x00000000


	if {$::DDRPS_ENABLE == 0 } {
		puts "Info : Config DDR: DDR is disabled"
	}
	if {$::DDRPS_ENABLE == 1 } {
		# run ddr init elf
		ddr_init
	}
}

# (5) config peripheral
proc config_peripheral { } {
	# Config ETH0, set gbe0：[5:4]: 01,plio;10,psio. [3:3]: 0:little endian; 1:big endian; default: 0. [2:0]: 000:GMII/MII; 001:RGMII; 100: RMII
	# register: CFG_CTRL_GBE0.ctrl_gbe0 = 0x21
	# 0xf8800140[5:0] = 0x21
	mask_write 0xf8800140 0x0000003f 0x00000021

}

# (6) config debug
proc config_debug { } {
}

proc platform_init { } {
	halt
	try {
		# (1) config psio
		puts "info : Config PSIO register"
		config_psio

		# (2) config clock
		puts "info : Config PLL register"
		config_clock
		
		# (3) config ddr
		config_ddr

		# (4) config ps_pl
		puts "info : Config PS-PL interface register"
		config_ps_pl

		# (5) config peripheral
		puts "info : Config Peripheral register"
		config_peripheral

		# (6) config debug
		puts "info : Config System register"
		config_debug
		config_system
		puts "info : Platfrom initialization Succeed"

	} on error {code options} {
		puts $code
		puts $options
		puts "Error : Platfrom initialization Failed"
	} on return {res options} {
		puts $res
		puts $options
		puts "Error : Platfrom initialization Failed"
	} finally {
	}

}

platform_init
