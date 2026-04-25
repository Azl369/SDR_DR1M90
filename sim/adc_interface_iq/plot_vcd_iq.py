#!/usr/bin/env python3
import argparse
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np


def sign_extend(v, width):
    mask = (1 << width) - 1
    v &= mask
    sign = 1 << (width - 1)
    return v - (1 << width) if (v & sign) else v


def parse_header(lines):
    vars_all = []
    for ln in lines:
        if ln.startswith("$var"):
            parts = ln.split()
            if len(parts) < 6:
                continue
            width = int(parts[2])
            code = parts[3]
            name = parts[4]
            vars_all.append((name, width, code))
        elif ln.startswith("$enddefinitions"):
            break
    return vars_all


def parse_vcd_iq(vcd_path, source="dbg"):
    with open(vcd_path, "r", encoding="utf-8", errors="ignore") as f:
        lines = f.readlines()

    vars_all = parse_header(lines)

    def first_code(var_name):
        for n, _, c in vars_all:
            if n == var_name:
                return c
        return None

    def width_by_code(code):
        for _, w, c in vars_all:
            if c == code:
                return w
        return 1

    if source == "dbg":
        name_i = "O_dbg_p0_data_i"
        name_q = "O_dbg_p0_data_q"
    else:
        name_i = "O_data_i"
        name_q = "O_data_q"

    code_i = first_code(name_i)
    code_q = first_code(name_q)
    code_en = first_code("O_data_en")
    code_clk = first_code("I_sys_clk")

    if not code_i or not code_q or not code_en or not code_clk:
        raise RuntimeError("VCD 中未找到必要信号（I/Q、O_data_en、I_sys_clk）")

    width_i = width_by_code(code_i)
    width_q = width_by_code(code_q)

    cur_i = 0
    cur_q = 0
    cur_en = 0
    cur_clk = 0
    i_list = []
    q_list = []

    in_defs = True
    for raw in lines:
        ln = raw.strip()
        if not ln:
            continue
        if in_defs:
            if ln.startswith("$enddefinitions"):
                in_defs = False
            continue

        if ln.startswith("#"):
            continue

        if ln[0] in ("0", "1"):
            val = 1 if ln[0] == "1" else 0
            code = ln[1:]
            if code == code_en:
                cur_en = val
            elif code == code_clk:
                prev_clk = cur_clk
                cur_clk = val
                # 在系统时钟上升沿、且数据有效时采样，避免事件边沿丢采样。
                if prev_clk == 0 and cur_clk == 1 and cur_en == 1:
                    i_list.append(sign_extend(cur_i, width_i))
                    q_list.append(sign_extend(cur_q, width_q))
            continue

        if ln[0] == "b":
            try:
                bval, code = ln[1:].split()
            except ValueError:
                continue
            if code == code_i:
                cur_i = int(bval.replace("x", "0").replace("z", "0"), 2)
            elif code == code_q:
                cur_q = int(bval.replace("x", "0").replace("z", "0"), 2)

    return np.array(i_list, dtype=np.float64), np.array(q_list, dtype=np.float64)


def main():
    ap = argparse.ArgumentParser(description="Plot IQ constellation and FFT from VCD")
    ap.add_argument("-i", "--input", default="sim_adc_interface_iq.vcd", help="input vcd")
    ap.add_argument("-o", "--output", default="sim_iq_spectrum_constellation.png", help="output png")
    ap.add_argument("--fs", type=float, default=1.0, help="sample rate Hz (default normalized)")
    ap.add_argument("-n", "--samples", type=int, default=0, help="limit IQ samples (0=all)")
    ap.add_argument("--source", choices=["dbg", "out"], default="dbg",
                    help="dbg: O_dbg_p0_data_i/q(12bit), out: O_data_i/q(16bit)")
    args = ap.parse_args()

    in_path = Path(args.input)
    if not in_path.is_absolute():
        in_path = Path.cwd() / in_path

    out_path = Path(args.output)
    if not out_path.is_absolute():
        out_path = Path.cwd() / out_path

    i_vals, q_vals = parse_vcd_iq(in_path, source=args.source)
    if len(i_vals) == 0:
        raise RuntimeError("未从 VCD 提取到有效 IQ 样本，请检查 O_data_en")

    if args.samples > 0:
        i_vals = i_vals[: args.samples]
        q_vals = q_vals[: args.samples]

    z = i_vals + 1j * q_vals

    n = len(z)
    win = np.hanning(n) if n > 1 else np.ones(n)
    spec = np.fft.fftshift(np.fft.fft(z * win))
    mag = np.abs(spec)
    mag_db = 20 * np.log10(mag / max(np.max(mag), 1e-12) + 1e-12)
    freq = np.fft.fftshift(np.fft.fftfreq(n, d=1.0 / args.fs))

    fig, axes = plt.subplots(2, 1, figsize=(12, 9), constrained_layout=True)

    axes[0].plot(freq, mag_db, linewidth=0.9)
    axes[0].set_title("IQ Spectrum from VCD")
    axes[0].set_xlabel("Frequency (Hz)" if args.fs != 1.0 else "Normalized Frequency")
    axes[0].set_ylabel("Magnitude (dBFS)")
    axes[0].grid(alpha=0.3)

    axes[1].scatter(i_vals, q_vals, s=5, alpha=0.55)
    axes[1].set_title("IQ Constellation from VCD")
    axes[1].set_xlabel("I")
    axes[1].set_ylabel("Q")
    axes[1].set_aspect("equal", adjustable="box")
    axes[1].grid(alpha=0.3)

    fig.suptitle(f"{in_path.name}  samples={len(i_vals)}", fontsize=12)
    fig.savefig(out_path, dpi=150)

    print(f"samples: {len(i_vals)}")
    print(f"saved: {out_path}")


if __name__ == "__main__":
    main()
