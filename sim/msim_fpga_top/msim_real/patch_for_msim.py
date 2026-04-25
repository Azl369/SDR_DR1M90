#!/usr/bin/env python3
"""Patch FPGA_TOP.v and FPGA_Reg.v for ModelSim compilation.

ModelSim compiles ALL generate branches even if they won't be elaborated,
so we need wire declarations for commented-out differential _N port signals.
Also adds forward reg declarations for signals used before declaration in FPGA_Reg.
"""
import os

os.chdir(os.path.expanduser('~/sim_fpga_top'))

# --- Patch FPGA_TOP.v ---
with open('rtl/FPGA_TOP.v', 'r') as f:
    lines = f.readlines()

# Find the parameter CMOS_LVDS line and insert after it
insert_block = [
    "// [SIM PATCH] wire declarations for commented-out differential ports\n",
    "wire I_DATA_CLK_N;\n",
    "wire I_RX_FRAME_N;\n",
    "wire I_RX_D0_N, I_RX_D1_N, I_RX_D2_N, I_RX_D3_N, I_RX_D4_N, I_RX_D5_N;\n",
    "wire O_TX_D0_N, O_TX_D1_N, O_TX_D2_N, O_TX_D3_N, O_TX_D4_N, O_TX_D5_N;\n",
    "wire O_TX_FRAME_N;\n",
    "wire O_FB_CLK_N;\n",
]

patched = False
new_lines = []
for line in lines:
    new_lines.append(line)
    if not patched and 'parameter' in line and 'CMOS_LVDS' in line and '`CMOS_LVDS' in line:
        new_lines.append("\n")
        new_lines.extend(insert_block)
        patched = True

with open('rtl/FPGA_TOP.v', 'w') as f:
    f.writelines(new_lines)

print(f"FPGA_TOP.v patched: {patched}")

# --- Patch FPGA_Reg.v ---
with open('rtl/FPGA_Reg.v', 'r') as f:
    lines = f.readlines()

# Find "output reg swap_port_sel" followed by ");" and insert after ");"
insert_block_reg = [
    "\n",
    "// [SIM PATCH] forward declarations to avoid vlog-2730\n",
    "reg [31:0] cnt_test;\n",
    "reg [1:0]  TDD_FDD_p0p1;\n",
    "reg        S_cnt_flag1;\n",
]

patched_reg = False
new_lines = []
found_swap = False
for line in lines:
    new_lines.append(line)
    if 'swap_port_sel' in line and 'output' in line:
        found_swap = True
    elif found_swap and ');' in line.strip():
        new_lines.extend(insert_block_reg)
        patched_reg = True
        found_swap = False  # reset

with open('rtl/FPGA_Reg.v', 'w') as f:
    f.writelines(new_lines)

print(f"FPGA_Reg.v patched: {patched_reg}")
print("Done.")
