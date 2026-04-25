#!/usr/bin/env python3
"""
Analyze rx_ddr.bin dumped from FPGA RX->DDR path.

Packed format per 64-bit word:
  [15:0]   = I0
  [31:16]  = Q0
  [47:32]  = I1
  [63:48]  = Q1

Valid payload bits:
  I0/Q0/I1/Q1 use low 12 bits as signed samples.

This script decodes the DDR dump, then plots:
  - CH0 time domain + FFT + constellation
  - CH1 time domain + FFT + constellation
  - Magnitude statistics for both channels
"""

import argparse
import os
import sys


def try_enable_project_venv():
    """Add project .venv site-packages to sys.path for accidental system-Python runs."""
    here = os.path.dirname(os.path.abspath(__file__))
    venv_site = os.path.normpath(os.path.join(here, "..", ".venv", "Lib", "site-packages"))
    if os.path.isdir(venv_site) and venv_site not in sys.path:
        sys.path.insert(0, venv_site)
        return venv_site
    return None


def import_plot_deps():
    try:
        import numpy as np
        import matplotlib.pyplot as plt
        return np, plt
    except Exception as e:
        venv_site = try_enable_project_venv()
        try:
            import numpy as np
            import matplotlib.pyplot as plt
            return np, plt
        except Exception:
            print(f"dependency import failed: {e}")
            if venv_site:
                print(f"tried project venv site-packages: {venv_site}")
            print(r"install with: .venv\Scripts\python.exe -m pip install numpy matplotlib")
            return None, None


def sign_extend_12(v):
    v &= 0xFFF
    return v - 0x1000 if (v & 0x800) else v


def decode_rx_ddr_u64_le(raw_bytes, np):
    """Decode little-endian 64-bit packed IQ words into CH0/CH1 arrays."""
    n_word = len(raw_bytes) // 8
    if n_word <= 0:
        return None

    words = np.frombuffer(raw_bytes[: n_word * 8], dtype="<u8")

    i0_u12 = (words >> 0) & 0xFFF
    q0_u12 = (words >> 16) & 0xFFF
    i1_u12 = (words >> 32) & 0xFFF
    q1_u12 = (words >> 48) & 0xFFF

    i0 = np.array([sign_extend_12(int(x)) for x in i0_u12], dtype=np.int16)
    q0 = np.array([sign_extend_12(int(x)) for x in q0_u12], dtype=np.int16)
    i1 = np.array([sign_extend_12(int(x)) for x in i1_u12], dtype=np.int16)
    q1 = np.array([sign_extend_12(int(x)) for x in q1_u12], dtype=np.int16)

    return (i0, q0), (i1, q1)


def plot_spectrum(i_data, q_data, fs, title, ax_time, ax_freq, np):
    """Plot time-domain waveform and FFT spectrum."""
    n_samp = len(i_data)
    if n_samp == 0:
        ax_time.text(0.5, 0.5, "No data", transform=ax_time.transAxes, ha="center")
        ax_freq.text(0.5, 0.5, "No data", transform=ax_freq.transAxes, ha="center")
        return

    iq = i_data.astype(np.float64) + 1j * q_data.astype(np.float64)

    t_us = np.arange(n_samp) / fs * 1e6
    ax_time.plot(t_us, i_data, label="I", alpha=0.8, lw=0.8)
    ax_time.plot(t_us, q_data, label="Q", alpha=0.8, lw=0.8)
    ax_time.set_xlabel("Time (us)")
    ax_time.set_ylabel("Amplitude")
    ax_time.set_title(f"{title} - Time Domain ({n_samp} samples)")
    ax_time.legend()
    ax_time.grid(True, alpha=0.3)

    window = np.blackman(n_samp)
    iq_win = iq * window
    spectrum = np.fft.fftshift(np.fft.fft(iq_win))
    freq = np.fft.fftshift(np.fft.fftfreq(n_samp, 1.0 / fs)) / 1e6
    mag_db = 20 * np.log10(np.abs(spectrum) / max(n_samp, 1) + 1e-12)

    ax_freq.plot(freq, mag_db, lw=0.8)
    ax_freq.set_xlabel("Frequency (MHz)")
    ax_freq.set_ylabel("Magnitude (dBFS)")
    ax_freq.set_title(f"{title} - FFT Spectrum")
    ax_freq.grid(True, alpha=0.3)

    peak_idx = np.argmax(mag_db)
    peak_freq = freq[peak_idx]
    peak_mag = mag_db[peak_idx]
    span_mhz = fs / 1e6
    ax_freq.annotate(
        f"{peak_freq:.3f} MHz\n{peak_mag:.1f} dB",
        xy=(peak_freq, peak_mag),
        xytext=(peak_freq + span_mhz * 0.08, peak_mag - 10),
        arrowprops=dict(arrowstyle="->", color="red"),
        color="red",
        fontsize=9,
    )


def plot_constellation(i_data, q_data, title, ax, np, max_points):
    """Plot IQ constellation."""
    n_samp = len(i_data)
    if n_samp == 0:
        ax.text(0.5, 0.5, "No data", transform=ax.transAxes, ha="center")
        return

    if max_points > 0 and n_samp > max_points:
        step = int(np.ceil(n_samp / float(max_points)))
    else:
        step = 1

    colors = np.arange(len(i_data[::step]))
    sc = ax.scatter(i_data[::step], q_data[::step], c=colors, cmap="viridis", s=8, alpha=0.7)
    ax.set_xlabel("I")
    ax.set_ylabel("Q")
    ax.set_title(f"{title} - Constellation ({len(i_data[::step])} pts)")
    ax.set_aspect("equal")
    ax.grid(True, alpha=0.3)
    ax.axhline(0, color="gray", linewidth=0.5)
    ax.axvline(0, color="gray", linewidth=0.5)
    return sc


def plot_magnitude_stats(ch0_i, ch0_q, ch1_i, ch1_q, ax, np):
    """Plot magnitude traces for both channels."""
    if len(ch0_i) == 0 and len(ch1_i) == 0:
        ax.text(0.5, 0.5, "No data", transform=ax.transAxes, ha="center")
        return

    if len(ch0_i) > 0:
        mag0 = np.sqrt(ch0_i.astype(np.float64) ** 2 + ch0_q.astype(np.float64) ** 2)
        ax.plot(mag0, lw=0.8, alpha=0.9, label=f"CH0 |IQ| mean={mag0.mean():.1f}")
    if len(ch1_i) > 0:
        mag1 = np.sqrt(ch1_i.astype(np.float64) ** 2 + ch1_q.astype(np.float64) ** 2)
        ax.plot(mag1, lw=0.8, alpha=0.9, label=f"CH1 |IQ| mean={mag1.mean():.1f}")

    ax.set_xlabel("Sample Index")
    ax.set_ylabel("Magnitude")
    ax.set_title("Per-Channel Magnitude")
    ax.legend()
    ax.grid(True, alpha=0.3)


def main():
    np, plt = import_plot_deps()
    if np is None or plt is None:
        return 1

    here = os.path.dirname(os.path.abspath(__file__))
    noos_dir = os.path.normpath(os.path.join(here, "..", "FD", "gc080x_noOS"))
    default_in = os.path.join(noos_dir, "rx_ddr.bin")

    parser = argparse.ArgumentParser(
        description="Decode rx_ddr.bin and generate FFT/time-domain/constellation plots."
    )
    parser.add_argument(
        "input",
        nargs="?",
        default=default_in,
        help="Input rx_ddr.bin path",
    )
    parser.add_argument(
        "--fs",
        type=float,
        default=15.36e6,
        help="Per-channel sample rate in Hz (default: 15.36e6)",
    )
    parser.add_argument(
        "-n",
        "--samples",
        type=int,
        default=0,
        help="Number of samples per channel to plot (0 means all)",
    )
    parser.add_argument(
        "--const-points",
        type=int,
        default=4000,
        help="Maximum points to draw in constellation",
    )
    parser.add_argument(
        "-o",
        "--output",
        default=None,
        help="Output PNG path (default: <input>_analysis.png)",
    )
    parser.add_argument(
        "--no-show",
        action="store_true",
        help="Do not call plt.show()",
    )
    args = parser.parse_args()

    input_path = os.path.normpath(args.input)
    if not os.path.exists(input_path):
        print(f"input file not found: {input_path}")
        return 1

    with open(input_path, "rb") as f:
        raw = f.read()

    decoded = decode_rx_ddr_u64_le(raw, np)
    if decoded is None:
        print("decode failed or input is empty")
        return 1

    (ch0_i, ch0_q), (ch1_i, ch1_q) = decoded

    if args.samples > 0:
        n_plot = min(args.samples, len(ch0_i), len(ch1_i))
        if n_plot <= 0:
            n_plot = min(args.samples, max(len(ch0_i), len(ch1_i)))
        ch0_i = ch0_i[:n_plot]
        ch0_q = ch0_q[:n_plot]
        ch1_i = ch1_i[:n_plot]
        ch1_q = ch1_q[:n_plot]

    print(f"Parsing: {input_path}")
    print(f"Total DDR words: {len(raw) // 8}")
    print(f"Decoded samples per channel: CH0={len(ch0_i)}, CH1={len(ch1_i)}")
    if len(ch0_i) > 0:
        print(f"CH0 I range: [{ch0_i.min()}, {ch0_i.max()}], Q range: [{ch0_q.min()}, {ch0_q.max()}]")
    if len(ch1_i) > 0:
        print(f"CH1 I range: [{ch1_i.min()}, {ch1_i.max()}], Q range: [{ch1_q.min()}, {ch1_q.max()}]")
    print(f"Using per-channel fs = {args.fs / 1e6:.2f} MSPS")

    fig = plt.figure(figsize=(20, 14))
    fig.suptitle(f"RX DDR Spectrum Analysis (fs = {args.fs / 1e6:.2f} MSPS per ch)", fontsize=14)

    ax_ch0_t = fig.add_subplot(3, 3, 1)
    ax_ch0_f = fig.add_subplot(3, 3, 2)
    ax_ch0_c = fig.add_subplot(3, 3, 3)
    plot_spectrum(ch0_i, ch0_q, args.fs, "CH0", ax_ch0_t, ax_ch0_f, np)
    sc0 = plot_constellation(ch0_i, ch0_q, "CH0", ax_ch0_c, np, args.const_points)
    if sc0 is not None:
        plt.colorbar(sc0, ax=ax_ch0_c, label="Sample index", shrink=0.8)

    ax_ch1_t = fig.add_subplot(3, 3, 4)
    ax_ch1_f = fig.add_subplot(3, 3, 5)
    ax_ch1_c = fig.add_subplot(3, 3, 6)
    plot_spectrum(ch1_i, ch1_q, args.fs, "CH1", ax_ch1_t, ax_ch1_f, np)
    sc1 = plot_constellation(ch1_i, ch1_q, "CH1", ax_ch1_c, np, args.const_points)
    if sc1 is not None:
        plt.colorbar(sc1, ax=ax_ch1_c, label="Sample index", shrink=0.8)

    ax_mag = fig.add_subplot(3, 1, 3)
    plot_magnitude_stats(ch0_i, ch0_q, ch1_i, ch1_q, ax_mag, np)

    fig.tight_layout()

    if args.output:
        out_png = os.path.normpath(args.output)
    else:
        root, _ = os.path.splitext(input_path)
        out_png = root + "_analysis.png"

    fig.savefig(out_png, dpi=150)
    print(f"Saved: {out_png}")

    if not args.no_show:
        plt.show()

    return 0


if __name__ == "__main__":
    sys.exit(main())
