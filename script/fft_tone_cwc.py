#!/usr/bin/env python3
"""
对 ChipWatcher 抓取的 tone_cwc.csv 做 FFT 谱分析
信号: S_fifo_write_data_i/q (12-bit signed, 16-bit packed with 4-bit header)
帧模式: Mode 4 (FDD 2R2T)
  - frame_6bit == -4 (即1100) => CH0 有效 (fifo0_write_en=1)
  - frame_6bit ==  3 (即0011) => CH1 有效 (fifo1_write_en=1)
采样率: DATA_CLK = 61.44 MHz, 每通道 IQ 速率 = 61.44/4 = 15.36 MSPS
"""

import csv
import numpy as np
import matplotlib.pyplot as plt
import sys
import os

def parse_cwc(csv_path):
    """解析 ChipWatcher CSV, 提取 CH0/CH1 的 I/Q 数据
    
    列结构 (0-indexed):
      0: Sample, 1: Trigger
      2: S_RX_FRAME[3:0] (bin), 3: S_RX_FRAME_6bit (dec)
      4: S_capture_en
      5: S_fifo0_write_en, 6: S_fifo1_write_en
      7: S_fifo_write_data_i (bin), 8: data_i (dec, "new_group" header)
      9: S_fifo_write_data_q (bin), 10: data_q (dec, "new_group" header)
      11: S_fifo_write_en, 12: S_fifo_write_en_tmp
    """
    ch0_i, ch0_q = [], []
    ch1_i, ch1_q = [], []

    with open(csv_path, 'r') as f:
        next(f)  # skip header
        for line in f:
            cols = line.strip().split(',')
            if len(cols) < 13:
                continue

            fifo0_en = int(cols[5])
            fifo1_en = int(cols[6])
            data_i   = int(cols[8])   # signed decimal
            data_q   = int(cols[10])  # signed decimal

            if fifo0_en == 1:  # CH0
                ch0_i.append(data_i)
                ch0_q.append(data_q)
            if fifo1_en == 1:  # CH1
                ch1_i.append(data_i)
                ch1_q.append(data_q)

    return (np.array(ch0_i), np.array(ch0_q),
            np.array(ch1_i), np.array(ch1_q))


def plot_spectrum(i_data, q_data, fs, title, ax_time, ax_freq):
    """画时域波形和 FFT 频谱"""
    N = len(i_data)
    if N == 0:
        ax_time.text(0.5, 0.5, 'No data', transform=ax_time.transAxes, ha='center')
        ax_freq.text(0.5, 0.5, 'No data', transform=ax_freq.transAxes, ha='center')
        return

    # 复信号
    iq = i_data + 1j * q_data

    # 时域
    t_us = np.arange(N) / fs * 1e6
    ax_time.plot(t_us, i_data, label='I', alpha=0.8)
    ax_time.plot(t_us, q_data, label='Q', alpha=0.8)
    ax_time.set_xlabel('Time (μs)')
    ax_time.set_ylabel('Amplitude')
    ax_time.set_title(f'{title} - Time Domain ({N} samples)')
    ax_time.legend()
    ax_time.grid(True, alpha=0.3)

    # FFT
    window = np.blackman(N)
    iq_win = iq * window
    spectrum = np.fft.fftshift(np.fft.fft(iq_win))
    freq = np.fft.fftshift(np.fft.fftfreq(N, 1/fs)) / 1e6  # MHz

    mag_db = 20 * np.log10(np.abs(spectrum) / N + 1e-12)

    ax_freq.plot(freq, mag_db)
    ax_freq.set_xlabel('Frequency (MHz)')
    ax_freq.set_ylabel('Magnitude (dBFS)')
    ax_freq.set_title(f'{title} - FFT Spectrum')
    ax_freq.grid(True, alpha=0.3)

    # 标注峰值
    peak_idx = np.argmax(mag_db)
    peak_freq = freq[peak_idx]
    peak_mag = mag_db[peak_idx]
    ax_freq.annotate(f'{peak_freq:.3f} MHz\n{peak_mag:.1f} dB',
                     xy=(peak_freq, peak_mag),
                     xytext=(peak_freq + fs/1e6*0.1, peak_mag - 10),
                     arrowprops=dict(arrowstyle='->', color='red'),
                     color='red', fontsize=9)


def plot_constellation(i_data, q_data, title, ax):
    """画 IQ 星座图"""
    N = len(i_data)
    if N == 0:
        ax.text(0.5, 0.5, 'No data', transform=ax.transAxes, ha='center')
        return

    colors = np.arange(N)
    sc = ax.scatter(i_data, q_data, c=colors, cmap='viridis', s=8, alpha=0.7)
    ax.set_xlabel('I')
    ax.set_ylabel('Q')
    ax.set_title(f'{title} - Constellation ({N} pts)')
    ax.set_aspect('equal')
    ax.grid(True, alpha=0.3)
    ax.axhline(0, color='gray', linewidth=0.5)
    ax.axvline(0, color='gray', linewidth=0.5)
    plt.colorbar(sc, ax=ax, label='Sample index', shrink=0.8)


def main():
    csv_path = os.path.join(os.path.dirname(__file__), '..', 'TD', 'cwc', 'tone_cwc.csv')
    if len(sys.argv) > 1:
        csv_path = sys.argv[1]

    print(f"Parsing: {csv_path}")
    ch0_i, ch0_q, ch1_i, ch1_q = parse_cwc(csv_path)
    print(f"CH0: {len(ch0_i)} samples, CH1: {len(ch1_i)} samples")

    if len(ch0_i) > 0:
        print(f"CH0 I range: [{ch0_i.min()}, {ch0_i.max()}], Q range: [{ch0_q.min()}, {ch0_q.max()}]")
    if len(ch1_i) > 0:
        print(f"CH1 I range: [{ch1_i.min()}, {ch1_i.max()}], Q range: [{ch1_q.min()}, {ch1_q.max()}]")

    # 采样率: DATA_CLK = 61.44 MHz, Mode4 FDD 2R2T => 每通道 fs = 61.44/4
    fs = 61.44e6 / 4  # 15.36 MSPS

    fig, axes = plt.subplots(2, 3, figsize=(18, 10))
    fig.suptitle('Tone CWC Spectrum Analysis (fs=15.36 MSPS)', fontsize=14)

    plot_spectrum(ch0_i, ch0_q, fs, 'CH0', axes[0, 0], axes[0, 1])
    plot_constellation(ch0_i, ch0_q, 'CH0', axes[0, 2])
    plot_spectrum(ch1_i, ch1_q, fs, 'CH1', axes[1, 0], axes[1, 1])
    plot_constellation(ch1_i, ch1_q, 'CH1', axes[1, 2])

    plt.tight_layout()

    out_png = csv_path.replace('.csv', '_fft.png')
    plt.savefig(out_png, dpi=150)
    print(f"Saved: {out_png}")
    plt.show()


if __name__ == '__main__':
    main()
