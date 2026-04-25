#!/usr/bin/env python3
import argparse
import math
import os
import struct
import sys


def _sign_extend(value, bits):
    sign_bit = 1 << (bits - 1)
    return (value ^ sign_bit) - sign_bit


def parse_iq_u32_le_low12(data):
    if len(data) % 4 != 0:
        data = data[: len(data) - (len(data) % 4)]

    count = len(data) // 4
    i_vals = []
    q_vals = []

    for k in range(count):
        word = struct.unpack_from("<I", data, k * 4)[0]
        # Each half-word carries metadata in upper bits. Use only low 12 bits.
        i_u12 = word & 0x0FFF
        q_u12 = (word >> 16) & 0x0FFF

        i_s16 = _sign_extend(i_u12, 12)
        q_s16 = _sign_extend(q_u12, 12)

        i_vals.append(i_s16)
        q_vals.append(q_s16)

    return i_vals, q_vals


def main():
    default_in = os.path.join(os.path.dirname(__file__), "adc_iq_1024.bin")
    default_out_dashboard = os.path.join(os.path.dirname(__file__), "adc_iq_dashboard.png")

    parser = argparse.ArgumentParser(
        description="Plot ADC IQ from uint32-packed binary (Q[31:16], I[15:0]), using low 12 bits."
    )
    parser.add_argument("-i", "--input", default=default_in, help="Input .bin file path")
    parser.add_argument("-o", "--output", default=default_out_dashboard, help="Output dashboard .png file path")
    parser.add_argument(
        "-n",
        "--samples",
        type=int,
        default=0,
        help="Number of IQ samples to plot (0 means all)",
    )
    parser.add_argument(
        "--no-show",
        action="store_true",
        help="Do not pop up interactive plot window",
    )
    args = parser.parse_args()

    if not os.path.isfile(args.input):
        print(f"input file not found: {args.input}")
        return 1

    try:
        import matplotlib.pyplot as plt
    except Exception as e:
        print(f"matplotlib import failed: {e}")
        print("install with: pip install matplotlib")
        return 2

    with open(args.input, "rb") as f:
        raw = f.read()

    i_vals, q_vals = parse_iq_u32_le_low12(raw)
    if len(i_vals) == 0:
        print("no valid IQ samples found in input file")
        return 3

    if args.samples > 0:
        i_vals = i_vals[: args.samples]
        q_vals = q_vals[: args.samples]

    x = list(range(len(i_vals)))

    # Frequency spectrum from complex IQ (normalized frequency axis)
    try:
        import numpy as np
    except Exception as e:
        print(f"numpy import failed: {e}")
        print("install with: pip install numpy")
        return 2

    z = np.array(i_vals, dtype=np.float64) + 1j * np.array(q_vals, dtype=np.float64)
    nfft = 1 << int(math.ceil(math.log2(max(8, len(z)))))
    spec = np.fft.fftshift(np.fft.fft(z, n=nfft))
    mag = np.abs(spec)
    mag_norm = mag / np.maximum(np.max(mag), 1e-12)
    mag_db = 20.0 * np.log10(np.maximum(mag_norm, 1e-12))
    freq = np.linspace(-0.5, 0.5, nfft, endpoint=False)

    fig = plt.figure(figsize=(13, 8))
    gs = fig.add_gridspec(2, 2, height_ratios=[1.2, 1.0])

    ax1 = fig.add_subplot(gs[0, :])
    ax1.plot(x, i_vals, linewidth=1.0, color="#1f77b4", label="I")
    ax1.plot(x, q_vals, linewidth=1.0, color="#d62728", label="Q")
    ax1.set_title("ADC I/Q Time Domain")
    ax1.set_xlabel("Sample Index")
    ax1.set_ylabel("Amplitude (signed 12-bit)")
    ax1.grid(True, alpha=0.3)
    ax1.legend(loc="upper right")

    ax2 = fig.add_subplot(gs[1, 0])
    ax2.plot(freq, mag_db, linewidth=1.0, color="#9467bd")
    ax2.set_title("ADC IQ Spectrum (Normalized, Peak=0 dB)")
    ax2.set_xlabel("Normalized Frequency (Fs)")
    ax2.set_ylabel("Magnitude (dB, normalized)")
    ax2.grid(True, alpha=0.3)

    ax3 = fig.add_subplot(gs[1, 1])
    ax3.plot(i_vals, q_vals, ".", markersize=2, alpha=0.7, color="#2ca02c")
    ax3.set_title("ADC I-Q Constellation")
    ax3.set_xlabel("I (signed 12-bit)")
    ax3.set_ylabel("Q (signed 12-bit)")
    ax3.grid(True, alpha=0.3)
    ax3.set_aspect("equal", adjustable="box")
    fig.tight_layout()
    fig.savefig(args.output, dpi=150)

    print(f"saved: {args.output}")
    print(f"samples: {len(i_vals)}")

    if not args.no_show:
        plt.show()
    return 0


if __name__ == "__main__":
    sys.exit(main())
