"""
ADC_Interface ch0/ch1 Spectrum Analysis v2
==========================================
Key finding: ch0 and ch1 outputs have ALTERNATING amplitude patterns.
Even unique samples: ch0=RX2(~300), ch1=RX1(~500)
Odd  unique samples: ch0=RX1(~500), ch1=RX2(~300)

This script:
1. Verifies the interleaving pattern
2. Separates RX1 and RX2 data streams
3. Performs FFT on properly separated data
4. Identifies channel mapping
"""
import re
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

# --- Parse CSV ---
def parse_verilog_val(s):
    s = s.strip()
    m = re.match(r"(-?)(\d+)'d(\d+)", s)
    if m:
        sign = -1 if m.group(1) == '-' else 1
        return sign * int(m.group(3))
    return int(s)

csv_path = r"e:\internal\dixinadc\project\sim\msim_fpga_top\msim_real\dump_ch0ch1.csv"

times, ch0_i, ch0_q, ch1_i, ch1_q, ch_en = [], [], [], [], [], []
with open(csv_path) as f:
    header = f.readline()
    for line in f:
        parts = line.strip().split(',')
        if len(parts) < 6:
            continue
        times.append(int(parts[0]))
        ch0_i.append(parse_verilog_val(parts[1]))
        ch0_q.append(parse_verilog_val(parts[2]))
        ch1_i.append(parse_verilog_val(parts[3]))
        ch1_q.append(parse_verilog_val(parts[4]))
        ch_en.append(parse_verilog_val(parts[5]))

ch0_i = np.array(ch0_i, dtype=float)
ch0_q = np.array(ch0_q, dtype=float)
ch1_i = np.array(ch1_i, dtype=float)
ch1_q = np.array(ch1_q, dtype=float)
ch_en = np.array(ch_en, dtype=int)
times = np.array(times, dtype=float)

N = len(ch0_i)
print(f"Total samples: {N}")
print(f"ch_en=1 count: {np.sum(ch_en)} / {N}")

# --- Skip initial transient ---
skip = 50
ch0_i_a, ch0_q_a = ch0_i[skip:], ch0_q[skip:]
ch1_i_a, ch1_q_a = ch1_i[skip:], ch1_q[skip:]
times_a = times[skip:]
Na = len(ch0_i_a)

# --- Compute IQ magnitudes ---
ch0_mag = np.sqrt(ch0_i_a**2 + ch0_q_a**2)
ch1_mag = np.sqrt(ch1_i_a**2 + ch1_q_a**2)

print(f"\n=== IQ Magnitude Statistics ===")
print(f"CH0 mag: min={ch0_mag.min():.1f}, max={ch0_mag.max():.1f}, mean={ch0_mag.mean():.1f}")
print(f"CH1 mag: min={ch1_mag.min():.1f}, max={ch1_mag.max():.1f}, mean={ch1_mag.mean():.1f}")

# --- Extract unique (transition) samples ---
def extract_unique_with_index(si, sq):
    """Extract unique samples and their original indices."""
    idx = [0]
    for k in range(1, len(si)):
        if si[k] != si[k-1] or sq[k] != sq[k-1]:
            idx.append(k)
    idx = np.array(idx)
    return si[idx], sq[idx], idx

ch0_ui, ch0_uq, ch0_uidx = extract_unique_with_index(ch0_i_a, ch0_q_a)
ch1_ui, ch1_uq, ch1_uidx = extract_unique_with_index(ch1_i_a, ch1_q_a)
print(f"\nCH0 unique samples: {len(ch0_ui)}")
print(f"CH1 unique samples: {len(ch1_ui)}")

# --- Verify alternating magnitude pattern ---
ch0_umag = np.sqrt(ch0_ui**2 + ch0_uq**2)
ch1_umag = np.sqrt(ch1_ui**2 + ch1_uq**2)

print(f"\n=== Unique Sample Magnitude Pattern (first 20) ===")
print(f"{'idx':>4s}  {'ch0_mag':>8s}  {'ch1_mag':>8s}  {'ch0~':>5s}  {'ch1~':>5s}")
for k in range(min(20, len(ch0_umag))):
    ch0_approx = 'RX1' if ch0_umag[k] > 400 else 'RX2'
    ch1_approx = 'RX1' if ch1_umag[k] > 400 else 'RX2'
    print(f"{k:4d}  {ch0_umag[k]:8.1f}  {ch1_umag[k]:8.1f}  {ch0_approx:>5s}  {ch1_approx:>5s}")

# Count alternating pattern
alt_count = 0
for k in range(1, len(ch0_umag)):
    # Check if ch0 magnitude alternates between ~300 and ~500
    prev_hi = ch0_umag[k-1] > 400
    curr_hi = ch0_umag[k] > 400
    if prev_hi != curr_hi:
        alt_count += 1
print(f"\nAlternating pattern score: {alt_count}/{len(ch0_umag)-1} "
      f"({100*alt_count/(len(ch0_umag)-1):.1f}%)")

# --- Separate RX1 and RX2 streams using magnitude threshold ---
# Threshold at 400 (midpoint between 300 and 500)
threshold = 400

# For each unique sample: classify ch0 as RX1 or RX2
ch0_is_rx1 = ch0_umag > threshold  # True when ch0 has RX1 data (~500 mag)

# Build RX1 stream: take ch0 when ch0_is_rx1, ch1 when not
# Build RX2 stream: take ch0 when NOT ch0_is_rx1, ch1 when yes
rx1_i = np.where(ch0_is_rx1, ch0_ui, ch1_ui)
rx1_q = np.where(ch0_is_rx1, ch0_uq, ch1_uq)
rx2_i = np.where(~ch0_is_rx1, ch0_ui, ch1_ui)
rx2_q = np.where(~ch0_is_rx1, ch0_uq, ch1_uq)

rx1_mag = np.sqrt(rx1_i**2 + rx1_q**2)
rx2_mag = np.sqrt(rx2_i**2 + rx2_q**2)
print(f"\n=== Separated Streams ===")
print(f"RX1 mag: min={rx1_mag.min():.1f}, max={rx1_mag.max():.1f}, mean={rx1_mag.mean():.1f}")
print(f"RX2 mag: min={rx2_mag.min():.1f}, max={rx2_mag.max():.1f}, mean={rx2_mag.mean():.1f}")
print(f"RX1 samples: {len(rx1_i)}, RX2 samples: {len(rx2_i)}")

# --- FFT Analysis ---
# Each unique sample comes from one FIFO64 read.
# Two unique samples = two FIFO64 reads = 4 FIFO50 reads = 4 LVDS sample periods
# But since we have BOTH ch0 and ch1 from EACH fifo64 read,
# the effective sample rate for the separated RX1/RX2 streams equals
# the fifo64 read rate (= unique sample rate)
#
# FIFO64 output rate ≈ number of unique samples / total time
time_span_s = (times_a[-1] - times_a[0]) * 1e-12
fs_fifo64 = len(ch0_ui) / time_span_s
print(f"\nFIFO64 output rate: {fs_fifo64/1e6:.2f} MHz")
print(f"Per-channel effective fs: {fs_fifo64/1e6:.2f} MHz")
# Expected: 30.72 MSPS / 2 channels * 2 (both in one read) = 15.36 MHz fifo64 reads
# But since each read gives both RX1+RX2, separated streams are at fs_fifo64

# However, the data is INTERLEAVED in ch0/ch1 — when we un-interleave,
# each separated sample came from a different physical time.
# Actually each fifo64 read captures ONE time-step of RX1 AND ONE of RX2.
# The RX1/RX2 data in a single fifo64 word are from the SAME time instant
# (they were the I/Q pair captured at the same DATA_CLK edge).
# So separated stream sample rate = fifo64 read rate.

# But note: the interleaving means even/odd unique samples DON'T correspond to
# consecutive time steps of a single channel — they correspond to consecutive FIFO reads.
# Since the FIFO preserves order and rate, each separated stream effectively sees
# one RX1 sample per FIFO64 read. But the alternating pattern tells us that from each
# FIFO64 read, we get one new RX1 sample AND one new RX2 sample (just swapped positions).
# So the separated streams ARE at the full update rate of the ADC (30.72 MSPS / 2 IQ channels).
# Input sample rate per IQ channel = 30.72 MSPS
# Each FIFO64 read yields one RX1 + one RX2 → fs_per_rx = fs_fifo64

fs_rx = fs_fifo64  # Sample rate for each separated RX stream

def compute_spectrum(sig_i, sig_q, fs):
    N = len(sig_i)
    win = np.hanning(N)
    cplx = (sig_i + 1j * sig_q) * win
    S = np.fft.fftshift(np.fft.fft(cplx))
    mag = np.abs(S)
    mag[mag < 1e-12] = 1e-12
    mag_dB = 20 * np.log10(mag / np.max(mag))
    freqs = np.fft.fftshift(np.fft.fftfreq(N, d=1/fs)) / 1e6
    return freqs, mag_dB

freq_rx1, mag_rx1 = compute_spectrum(rx1_i, rx1_q, fs_rx)
freq_rx2, mag_rx2 = compute_spectrum(rx2_i, rx2_q, fs_rx)

# Also do FFT on the raw interleaved ch0/ch1 for comparison
freq_ch0, mag_ch0 = compute_spectrum(ch0_ui, ch0_uq, fs_fifo64)
freq_ch1, mag_ch1 = compute_spectrum(ch1_ui, ch1_uq, fs_fifo64)

# --- Peak finder ---
def find_peaks(mag_dB, freqs, n=5):
    peaks = []
    for i in range(1, len(mag_dB) - 1):
        if mag_dB[i] > mag_dB[i-1] and mag_dB[i] > mag_dB[i+1] and mag_dB[i] > -60:
            peaks.append((freqs[i], mag_dB[i]))
    peaks.sort(key=lambda x: x[1], reverse=True)
    return peaks[:n]

# Expected tones
f_rx1_exp = 30.72e6 / 64  # 0.48 MHz
f_rx2_exp = 30.72e6 / 32  # 0.96 MHz

print(f"\n=== Separated RX1 Stream (expected: amp=500, f={f_rx1_exp/1e6:.3f} MHz) ===")
peaks_rx1 = find_peaks(mag_rx1, freq_rx1)
for f, m in peaks_rx1:
    print(f"  {f:+8.3f} MHz : {m:+6.1f} dB")

print(f"\n=== Separated RX2 Stream (expected: amp=300, f={f_rx2_exp/1e6:.3f} MHz) ===")
peaks_rx2 = find_peaks(mag_rx2, freq_rx2)
for f, m in peaks_rx2:
    print(f"  {f:+8.3f} MHz : {m:+6.1f} dB")

print(f"\n=== Raw CH0 (interleaved) ===")
peaks_ch0 = find_peaks(mag_ch0, freq_ch0)
for f, m in peaks_ch0:
    print(f"  {f:+8.3f} MHz : {m:+6.1f} dB")

print(f"\n=== Raw CH1 (interleaved) ===")
peaks_ch1 = find_peaks(mag_ch1, freq_ch1)
for f, m in peaks_ch1:
    print(f"  {f:+8.3f} MHz : {m:+6.1f} dB")

# --- SFDR calculation for separated streams ---
def calc_sfdr(peaks):
    if len(peaks) < 2:
        return float('inf')
    return peaks[0][1] - peaks[1][1]

sfdr_rx1 = calc_sfdr(peaks_rx1)
sfdr_rx2 = calc_sfdr(peaks_rx2)
print(f"\n=== Quality Metrics ===")
print(f"RX1 SFDR: {sfdr_rx1:.1f} dB")
print(f"RX2 SFDR: {sfdr_rx2:.1f} dB")

# --- Plot ---
fig, axes = plt.subplots(4, 2, figsize=(16, 18))
fig.suptitle('ADC_Interface ch0/ch1 Analysis — Channel Interleaving Fix\n'
             'TB: RX1=500@fs/64(0.48MHz), RX2=300@fs/32(0.96MHz)', fontsize=13)

# Row 0: Magnitude pattern
ax = axes[0, 0]
ax.plot(ch0_umag[:100], 'b.-', markersize=3, label='CH0 |IQ|')
ax.plot(ch1_umag[:100], 'r.-', markersize=3, label='CH1 |IQ|')
ax.axhline(threshold, color='gray', ls='--', alpha=0.5, label='Threshold=400')
ax.axhline(500, color='g', ls=':', alpha=0.3, label='RX1 amp=500')
ax.axhline(300, color='orange', ls=':', alpha=0.3, label='RX2 amp=300')
ax.set_xlabel('Unique sample index')
ax.set_ylabel('IQ Magnitude')
ax.set_title('CH0/CH1 Alternating Magnitude Pattern')
ax.legend(fontsize=7)
ax.grid(True, alpha=0.3)

ax = axes[0, 1]
ax.hist(ch0_umag, bins=50, alpha=0.6, label='CH0')
ax.hist(ch1_umag, bins=50, alpha=0.6, label='CH1')
ax.axvline(threshold, color='gray', ls='--')
ax.set_xlabel('IQ Magnitude')
ax.set_ylabel('Count')
ax.set_title('Magnitude Distribution (two clusters)')
ax.legend()
ax.grid(True, alpha=0.3)

# Row 1: Separated time domain
t_unique_us = times_a[ch0_uidx] / 1e6
ax = axes[1, 0]
ax.plot(t_unique_us[:200], rx1_i[:200], 'b-', alpha=0.7, linewidth=0.8, label='RX1 I')
ax.plot(t_unique_us[:200], rx1_q[:200], 'r-', alpha=0.7, linewidth=0.8, label='RX1 Q')
ax.set_xlabel('Time (us)')
ax.set_ylabel('Amplitude')
ax.set_title(f'Separated RX1 Time Domain (amp≈500, {len(rx1_i)} pts)')
ax.legend(fontsize=8)
ax.grid(True, alpha=0.3)

ax = axes[1, 1]
ax.plot(t_unique_us[:200], rx2_i[:200], 'b-', alpha=0.7, linewidth=0.8, label='RX2 I')
ax.plot(t_unique_us[:200], rx2_q[:200], 'r-', alpha=0.7, linewidth=0.8, label='RX2 Q')
ax.set_xlabel('Time (us)')
ax.set_ylabel('Amplitude')
ax.set_title(f'Separated RX2 Time Domain (amp≈300, {len(rx2_i)} pts)')
ax.legend(fontsize=8)
ax.grid(True, alpha=0.3)

# Row 2: Separated RX1/RX2 spectrum
ax = axes[2, 0]
ax.plot(freq_rx1, mag_rx1, linewidth=0.8, color='blue')
ax.axvline(-f_rx1_exp/1e6, color='r', ls='--', alpha=0.7, label=f'Expected: -{f_rx1_exp/1e6:.2f} MHz')
ax.set_xlabel('Frequency (MHz)')
ax.set_ylabel('Magnitude (dB)')
ax.set_title(f'Separated RX1 IQ Spectrum (SFDR={sfdr_rx1:.1f}dB)')
ax.set_ylim([-80, 5])
ax.legend(fontsize=8)
ax.grid(True, alpha=0.3)

ax = axes[2, 1]
ax.plot(freq_rx2, mag_rx2, linewidth=0.8, color='darkorange')
ax.axvline(-f_rx2_exp/1e6, color='r', ls='--', alpha=0.7, label=f'Expected: -{f_rx2_exp/1e6:.2f} MHz')
ax.set_xlabel('Frequency (MHz)')
ax.set_ylabel('Magnitude (dB)')
ax.set_title(f'Separated RX2 IQ Spectrum (SFDR={sfdr_rx2:.1f}dB)')
ax.set_ylim([-80, 5])
ax.legend(fontsize=8)
ax.grid(True, alpha=0.3)

# Row 3: Raw interleaved ch0/ch1 spectrum for comparison
ax = axes[3, 0]
ax.plot(freq_ch0, mag_ch0, linewidth=0.8, color='gray')
ax.axvline(-f_rx1_exp/1e6, color='g', ls='--', alpha=0.5, label='RX1')
ax.axvline(-f_rx2_exp/1e6, color='r', ls='--', alpha=0.5, label='RX2')
ax.set_xlabel('Frequency (MHz)')
ax.set_ylabel('Magnitude (dB)')
ax.set_title('Raw CH0 (interleaved RX1+RX2)')
ax.set_ylim([-80, 5])
ax.legend(fontsize=8)
ax.grid(True, alpha=0.3)

ax = axes[3, 1]
ax.plot(freq_ch1, mag_ch1, linewidth=0.8, color='gray')
ax.axvline(-f_rx1_exp/1e6, color='g', ls='--', alpha=0.5, label='RX1')
ax.axvline(-f_rx2_exp/1e6, color='r', ls='--', alpha=0.5, label='RX2')
ax.set_xlabel('Frequency (MHz)')
ax.set_ylabel('Magnitude (dB)')
ax.set_title('Raw CH1 (interleaved RX1+RX2)')
ax.set_ylim([-80, 5])
ax.legend(fontsize=8)
ax.grid(True, alpha=0.3)

plt.tight_layout()
plt.savefig(r'e:\internal\dixinadc\project\sim\msim_fpga_top\msim_real\ch0ch1_spectrum_v2.png', dpi=150)
plt.show()
print("\nPlot saved to ch0ch1_spectrum_v2.png")
