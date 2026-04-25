#!/usr/bin/env python3
"""
对 ChipWatcher 抓取的 FIFO50 读侧数据 (SYS 250MHz 域) 做 FFT 谱分析 + 星座图

信号: S_data_fifo_data[49:0] (FIFO50 输出, 50-bit 打包)
打包格式:
  di = {18'b0, ensm_pin_control[1:0], fifo_write_data_q_tmp[13:0], fifo_write_data_i_tmp[15:0]}
  - bits[11:0]  = I[11:0]  (有符号 12-bit)
  - bits[27:16] = Q[11:0]  (有符号 12-bit)
  - bit[29]     = channel   (0=CH0, 1=CH1)
  - bits[31:30] = ensm_pin_control
  - bit[12]     = 1 (有效标记, 来自 {4'b0001, I[11:0]})
  - bit[28]     = 0 (Q高位填充)

FIFO50 读延迟: 1个 SYS 时钟周期
  -> 当 S_data_fifo_read_en[N]=1 时, S_data_fifo_data[N+1] 为有效新数据

采样率说明:
  DATA_CLK = 61.44 MHz, Mode 4 FDD 2R2T, 4 DATA_CLK周期/帧
  每通道 fs = 61.44 / 4 = 15.36 MSPS
"""

import csv
import numpy as np
import matplotlib
import matplotlib.pyplot as plt
import sys
import os


def parse_fifo50_csv(csv_path):
    """解析 FIFO50 CWC CSV

    列结构:
      0: Sample
      1: Trigger
      2: S_data_fifo_data[49:0]  (decimal 或 binary string)
      3: S_data_fifo_read_en
      4: S_rd_data_count[7:0]    (binary string)
    """
    samples = []
    with open(csv_path, 'r') as f:
        next(f)  # skip header
        for line in f:
            cols = line.strip().split(',')
            if len(cols) < 5:
                continue
            idx      = int(cols[0])
            data_str = cols[2].strip()
            # 自动检测: 如果只含0/1且长度>=32则为二进制
            if all(c in '01' for c in data_str) and len(data_str) >= 32:
                data = int(data_str, 2)
            else:
                data = int(data_str)
            read_en  = int(cols[3])
            rd_cnt_str = cols[4].strip()
            if all(c in '01' for c in rd_cnt_str) and len(rd_cnt_str) >= 4:
                rd_cnt = int(rd_cnt_str, 2)
            else:
                rd_cnt = int(rd_cnt_str)
            samples.append((idx, data, read_en, rd_cnt))
    return samples


def decode_fifo50_word(data_val):
    """从 50-bit 打包整数中解码 I, Q, channel

    Returns: (i_val, q_val, channel)
      i_val: signed 12-bit I 数据 (-2048 ~ +2047)
      q_val: signed 12-bit Q 数据 (-2048 ~ +2047)
      channel: 0=CH0, 1=CH1
    """
    i_raw = data_val & 0xFFF
    q_raw = (data_val >> 16) & 0xFFF
    ch    = (data_val >> 29) & 1

    # 有符号 12-bit 扩展
    i_val = i_raw - 4096 if i_raw >= 2048 else i_raw
    q_val = q_raw - 4096 if q_raw >= 2048 else q_raw

    return i_val, q_val, ch


def extract_valid_iq(samples):
    """提取有效 IQ 数据

    FIFO50 读延迟 1 拍: read_en[N]=1 => data[N+1] 为有效新数据
    """
    ch0_i, ch0_q = [], []
    ch1_i, ch1_q = [], []

    for n in range(1, len(samples)):
        prev_read_en = samples[n - 1][2]
        if prev_read_en == 1:
            data = samples[n][1]
            i_val, q_val, ch = decode_fifo50_word(data)
            if ch == 0:
                ch0_i.append(i_val)
                ch0_q.append(q_val)
            else:
                ch1_i.append(i_val)
                ch1_q.append(q_val)

    return ((np.array(ch0_i), np.array(ch0_q)),
            (np.array(ch1_i), np.array(ch1_q)))


def plot_spectrum(i_data, q_data, fs, title, ax_time, ax_freq):
    """画时域波形和 FFT 频谱"""
    N = len(i_data)
    if N == 0:
        ax_time.text(0.5, 0.5, 'No data', transform=ax_time.transAxes, ha='center')
        ax_freq.text(0.5, 0.5, 'No data', transform=ax_freq.transAxes, ha='center')
        return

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

    # FFT (Blackman 窗)
    window = np.blackman(N)
    iq_win = iq * window
    spectrum = np.fft.fftshift(np.fft.fft(iq_win))
    freq = np.fft.fftshift(np.fft.fftfreq(N, 1.0 / fs)) / 1e6  # MHz
    mag_db = 20 * np.log10(np.abs(spectrum) / N + 1e-12)

    ax_freq.plot(freq, mag_db)
    ax_freq.set_xlabel('Frequency (MHz)')
    ax_freq.set_ylabel('Magnitude (dBFS)')
    ax_freq.set_title(f'{title} - FFT Spectrum')
    ax_freq.grid(True, alpha=0.3)

    # 标注峰值
    peak_idx = np.argmax(mag_db)
    peak_freq = freq[peak_idx]
    peak_mag  = mag_db[peak_idx]
    ax_freq.annotate(f'{peak_freq:.3f} MHz\n{peak_mag:.1f} dB',
                     xy=(peak_freq, peak_mag),
                     xytext=(peak_freq + fs / 1e6 * 0.1, peak_mag - 10),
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


def plot_fifo_status(samples, ax):
    """画 FIFO rd_data_count 和 read_en 状态"""
    idxs     = [s[0] for s in samples]
    read_ens = [s[2] for s in samples]
    rd_cnts  = [s[3] for s in samples]

    ax.plot(idxs, rd_cnts, label='rd_data_count', alpha=0.8, linewidth=0.8)
    ax.fill_between(idxs, 0, [e * max(rd_cnts) for e in read_ens],
                    alpha=0.2, color='red', label='read_en (scaled)')
    ax.set_xlabel('CWC Sample (SYS 250MHz)')
    ax.set_ylabel('Count')
    ax.set_title('FIFO50 Read Status')
    ax.legend()
    ax.grid(True, alpha=0.3)


def main():
    csv_path = os.path.join(os.path.dirname(__file__), '..', 'TD', 'cwc', 'tone_cwc_datafifo50_4096_0425.csv')
    if len(sys.argv) > 1:
        csv_path = sys.argv[1]

    print(f"Parsing: {csv_path}")
    samples = parse_fifo50_csv(csv_path)
    print(f"Total CWC samples: {len(samples)}")

    (ch0_i, ch0_q), (ch1_i, ch1_q) = extract_valid_iq(samples)
    print(f"Valid reads: CH0={len(ch0_i)}, CH1={len(ch1_i)}, Total={len(ch0_i)+len(ch1_i)}")

    if len(ch0_i) > 0:
        print(f"CH0 I range: [{ch0_i.min()}, {ch0_i.max()}], Q range: [{ch0_q.min()}, {ch0_q.max()}]")
    if len(ch1_i) > 0:
        print(f"CH1 I range: [{ch1_i.min()}, {ch1_i.max()}], Q range: [{ch1_q.min()}, {ch1_q.max()}]")

    # ---- 采样率 ----
    # DATA_CLK = 61.44 MHz, Mode 4 FDD 2R2T, 4 DATA_CLK / IQ sample
    # 每通道 fs = 61.44 / 4 = 15.36 MSPS
    fs = 15.36e6
    print(f"Using per-channel fs = {fs/1e6:.2f} MSPS")

    # ---- 绘图 ----
    fig = plt.figure(figsize=(20, 14))
    fig.suptitle(f'FIFO50 Read-Side Spectrum Analysis  (fs = {fs/1e6:.2f} MSPS per ch)', fontsize=14)

    # CH0: time, fft, constellation
    ax_ch0_t = fig.add_subplot(3, 3, 1)
    ax_ch0_f = fig.add_subplot(3, 3, 2)
    ax_ch0_c = fig.add_subplot(3, 3, 3)
    plot_spectrum(ch0_i, ch0_q, fs, 'CH0', ax_ch0_t, ax_ch0_f)
    plot_constellation(ch0_i, ch0_q, 'CH0', ax_ch0_c)

    # CH1: time, fft, constellation
    ax_ch1_t = fig.add_subplot(3, 3, 4)
    ax_ch1_f = fig.add_subplot(3, 3, 5)
    ax_ch1_c = fig.add_subplot(3, 3, 6)
    plot_spectrum(ch1_i, ch1_q, fs, 'CH1', ax_ch1_t, ax_ch1_f)
    plot_constellation(ch1_i, ch1_q, 'CH1', ax_ch1_c)

    # FIFO status
    ax_fifo = fig.add_subplot(3, 1, 3)
    plot_fifo_status(samples, ax_fifo)

    plt.tight_layout()

    out_png = csv_path.replace('.csv', '_fft.png')
    plt.savefig(out_png, dpi=150)
    print(f"Saved: {out_png}")
    plt.show()


if __name__ == '__main__':
    main()
