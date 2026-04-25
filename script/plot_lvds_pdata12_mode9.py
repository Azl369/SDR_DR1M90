#!/usr/bin/env python3
# dump_image lvds_rx_pdata12_4096.bin 0x820C080 0x4000



import argparse
import math
import os
import struct
import sys


def sign_extend_12(v):
    return v - 4096 if (v & 0x800) else v


def load_packed_iq_u32le(path):
    # FPGA LVDS_RX_Capture PACK_MODE=5 format:
    #   each uint32 = {8'h00, Q[11:0], I[11:0]}
    #   bits[11: 0] = I (posedge / S_P0_DATA_I)
    #   bits[23:12] = Q (negedge / S_P0_DATA_Q)
    #   bits[31:24] = 0x00
    # Returns (i_list, q_list) of unsigned 12-bit integers.
    with open(path, "rb") as f:
        data = f.read()
    if len(data) < 4:
        return [], []
    valid = len(data) - (len(data) % 4)
    i_out = []
    q_out = []
    for off in range(0, valid, 4):
        w = struct.unpack_from("<I", data, off)[0]
        i_out.append(w & 0x0FFF)
        q_out.append((w >> 12) & 0x0FFF)
    return i_out, q_out


def decode_packed_iq(i_u12, q_u12, swap=False):
    # swap=True exchanges I and Q (for polarity / cable swap debug)
    if swap:
        i_u12, q_u12 = q_u12, i_u12
    n = min(len(i_u12), len(q_u12))
    i_s = [sign_extend_12(v) for v in i_u12[:n]]
    q_s = [sign_extend_12(v) for v in q_u12[:n]]
    return i_s, q_s


def main():
    _here = os.path.dirname(os.path.abspath(__file__))
    _noOS = os.path.normpath(os.path.join(_here, "..", "FD", "gc080x_noOS"))
    default_in = os.path.join(_noOS, "lvds_rx_pdata12_4096.bin")
    default_prefix = os.path.join(_noOS, "lvds_mode9")

    parser = argparse.ArgumentParser(
        description="Plot time/spectrum/constellation from dumped raw S_RX_PDATA12 in BBP_MODE=9."
    )
    parser.add_argument("-i", "--input", default=default_in,
                        help="Input .bin (uint32 LE, {8'h00,Q[11:0],I[11:0]} packed)")
    parser.add_argument("-o", "--out-prefix", default=default_prefix, help="Output prefix for png file")
    parser.add_argument("--fs", type=float, default=1.0, help="Sample rate in Hz")
    parser.add_argument(
        "--time-view",
        choices=["iq", "complex", "raw"],
        default="iq",
        help="Time-domain view: iq(I/Q lines), complex(re/im/mag), raw(I channel raw)",
    )
    parser.add_argument("-n", "--samples", type=int, default=0, help="IQ samples to plot (0 means all)")
    parser.add_argument("--swap-iq", action="store_true",
                        help="Swap I and Q channels (polarity debug)")
    parser.add_argument("--no-show", action="store_true", help="Do not open interactive window")
    args = parser.parse_args()

    if not os.path.isfile(args.input):
        print(f"input file not found: {args.input}")
        return 1

    try:
        import numpy as np
        import matplotlib.pyplot as plt
    except Exception as e:
        print(f"import failed: {e}")
        print("install with: pip install numpy matplotlib")
        return 2

    # Each u32 = {8'h00, Q[11:0], I[11:0]}  (PACK_MODE=5, S_adc_dbg_iq_pack)
    i_raw, q_raw = load_packed_iq_u32le(args.input)
    if len(i_raw) < 2:
        print("not enough samples in file")
        return 3

    i_vals, q_vals = decode_packed_iq(i_raw, q_raw, swap=args.swap_iq)
    raw_signed = np.array(i_vals, dtype=np.float64)   # for --time-view raw

    if args.samples > 0:
        i_vals = i_vals[: args.samples]
        q_vals = q_vals[: args.samples]
        raw_signed = raw_signed[: args.samples]
    if len(i_vals) == 0:
        print("no IQ samples after decode")
        return 4

    x = np.arange(len(i_vals))
    z = np.array(i_vals, dtype=np.float64) + 1j * np.array(q_vals, dtype=np.float64)

    nfft = 1 << int(math.ceil(math.log2(max(8, len(z)))))
    spec = np.fft.fftshift(np.fft.fft(z, n=nfft))
    mag = np.abs(spec)
    mag_norm = mag / np.maximum(np.max(mag), 1e-12)
    mag_db = 20.0 * np.log10(np.maximum(mag_norm, 1e-12))
    freq = np.fft.fftshift(np.fft.fftfreq(nfft, d=1.0 / args.fs))

    dash_png = f"{args.out_prefix}_dashboard.png"

    fig4 = plt.figure(figsize=(13, 8))
    gs = fig4.add_gridspec(2, 2, height_ratios=[1.2, 1.0])
    bx1 = fig4.add_subplot(gs[0, :])
    bx2 = fig4.add_subplot(gs[1, 0])
    bx3 = fig4.add_subplot(gs[1, 1])

    if args.time_view == "iq":
        bx1.plot(x, i_vals, lw=1.0, label="I")
        bx1.plot(x, q_vals, lw=1.0, label="Q")
        bx1.set_title("Mode9 Time Domain (I/Q)")
        bx1.set_ylabel("Amplitude")
    elif args.time_view == "complex":
        z_abs = np.abs(z)
        bx1.plot(x, np.real(z), lw=1.0, label="Re{z}=I")
        bx1.plot(x, np.imag(z), lw=1.0, label="Im{z}=Q")
        bx1.plot(x, z_abs, lw=1.0, label="|z|")
        bx1.set_title("Mode9 Time Domain (Complex)")
        bx1.set_ylabel("Amplitude")
    else:
        xr = np.arange(len(raw_signed))
        bx1.step(xr, raw_signed, where="post", lw=1.0, label="I channel (raw)")
        bx1.set_title("Mode9 Time Domain (I channel raw)")
        bx1.set_ylabel("Amplitude (signed 12-bit)")
    bx1.set_xlabel("Sample Index")
    bx1.grid(True, alpha=0.3)
    bx1.legend(loc="upper right")

    bx2.plot(freq, mag_db, lw=1.0)
    bx2.set_title("Mode9 Spectrum")
    bx2.set_xlabel("Frequency (Hz)")
    bx2.set_ylabel("Magnitude (dB)")
    bx2.grid(True, alpha=0.3)

    bx3.plot(i_vals, q_vals, ".", ms=2, alpha=0.7)
    bx3.set_title("Mode9 Constellation")
    bx3.set_xlabel("I")
    bx3.set_ylabel("Q")
    bx3.grid(True, alpha=0.3)
    bx3.set_aspect("equal", adjustable="box")
    fig4.tight_layout()
    fig4.savefig(dash_png, dpi=150)

    print(f"decoded IQ samples: {len(i_vals)}")
    print(f"saved: {dash_png}")

    if not args.no_show:
        plt.show()
    return 0


if __name__ == "__main__":
    sys.exit(main())
