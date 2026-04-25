#!/usr/bin/env python3
"""
Generate synthetic IQ sine-wave test data matching the FPGA LVDS sequential stream format.

Output format: N x uint32 LE
  Each word carries ONE 12-bit sample in the low 12 bits (upper 20 bits = 0).
  Interleave order:  word[0]=I0, word[1]=Q0, word[2]=I1, word[3]=Q1, ...
  This is the format consumed by load_low12_u32le + decode_mode9_swap0
  in plot_lvds_pdata12_mode9.py.

Default output: ../FD/gc080x_noOS/lvds_rx_pdata12_4096.bin  (4096 words = 2048 IQ pairs)

Usage examples:
  python gen_test_sine.py
  python gen_test_sine.py --fs 30.72e6 --freq 3e6 --amp 2000
  python gen_test_sine.py --fs 61.44e6 --freq 3e6 -o my_test.bin
"""
import argparse
import math
import os
import struct


def clip12(x):
    return max(-2048, min(2047, int(round(x)))) & 0xFFF


def main():
    _here = os.path.dirname(os.path.abspath(__file__))
    _noOS = os.path.normpath(os.path.join(_here, "..", "FD", "gc080x_noOS"))
    default_out = os.path.join(_noOS, "lvds_rx_pdata12_4096.bin")

    parser = argparse.ArgumentParser(
        description="Generate 3 MHz complex IQ sine test data for plot_lvds_pdata12_mode9.py"
    )
    parser.add_argument("-o", "--output",  default=default_out,
                        help="Output .bin path (default: gc080x_noOS/lvds_rx_pdata12_4096.bin)")
    parser.add_argument("--fs",   type=float, default=30.72e6,
                        help="Sample rate in Hz (default 30.72e6)")
    parser.add_argument("--freq", type=float, default=3e6,
                        help="Tone frequency in Hz (default 3e6)")
    parser.add_argument("--amp",  type=float, default=2000.0,
                        help="Peak amplitude 0-2047 (default 2000)")
    parser.add_argument("--words", type=int, default=4096,
                        help="Number of IQ pairs (= number of u32 words, default 4096)")
    parser.add_argument("--dc-i", type=float, default=0.0, help="DC offset added to I")
    parser.add_argument("--dc-q", type=float, default=0.0, help="DC offset added to Q")
    args = parser.parse_args()

    n_pairs = args.words
    amp     = min(abs(args.amp), 2047.0)
    fs      = args.fs
    f0      = args.freq

    # Frequency ratio check
    if f0 >= fs / 2:
        print(f"WARNING: freq {f0/1e6:.3f} MHz >= Nyquist {fs/2/1e6:.3f} MHz")

    out_dir = os.path.dirname(args.output)
    if out_dir:
        os.makedirs(out_dir, exist_ok=True)

    # Packed format matching FPGA LVDS_RX_Capture PACK_MODE=5:
    #   uint32 = {8'h00, Q[11:0], I[11:0]}
    words = []
    for k in range(n_pairs):
        phase = 2.0 * math.pi * f0 * k / fs
        i_u12 = clip12(amp * math.cos(phase) + args.dc_i)
        q_u12 = clip12(amp * math.sin(phase) + args.dc_q)
        words.append((q_u12 << 12) | i_u12)

    with open(args.output, "wb") as f:
        for w in words:
            f.write(struct.pack("<I", w))

    print(f"fs     = {fs/1e6:.4f} MHz")
    print(f"freq   = {f0/1e6:.4f} MHz")
    print(f"amp    = {amp:.0f}  (12-bit peak, full scale = 2047)")
    print(f"pairs  = {n_pairs}  ({n_pairs} words, {n_pairs*4} bytes)")
    print(f"output = {args.output}")
    print()
    print("Plot command:")
    print(f"  python plot_lvds_pdata12_mode9.py --fs {fs:.0f}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
