"""
Spectrum analysis of ADC_Interface ch0/ch1 output from ModelSim simulation.

TB test pattern:
  RX1: 500*sin(2*pi*n/64), 500*cos(2*pi*n/64)  → tone at fs/64
  RX2: 300*sin(2*pi*n/32), 300*cos(2*pi*n/32)  → tone at fs/32

Expected: ch0/ch1 should show single tones matching the input pattern.
"""
import re
import numpy as np
import matplotlib.pyplot as plt

# --- Parse CSV ---
def parse_verilog_val(s):
    """Parse values like 12'd294, -12'd58, 16'd4511"""
    s = s.strip()
    m = re.match(r"(-?)(\d+)'d(\d+)", s)
    if m:
        sign = -1 if m.group(1) == '-' else 1
        return sign * int(m.group(3))
    return int(s)

csv_path = r"e:\internal\dixinadc\project\sim\msim_fpga_top\msim_real\dump_ch0ch1.csv"

times, ch0_i, ch0_q, ch1_i, ch1_q = [], [], [], [], []
with open(csv_path) as f:
    header = f.readline()
    for line in f:
        parts = line.strip().split(',')
        if len(parts) < 5:
            continue
        times.append(int(parts[0]))
        ch0_i.append(parse_verilog_val(parts[1]))
        ch0_q.append(parse_verilog_val(parts[2]))
        ch1_i.append(parse_verilog_val(parts[3]))
        ch1_q.append(parse_verilog_val(parts[4]))

ch0_i = np.array(ch0_i, dtype=float)
ch0_q = np.array(ch0_q, dtype=float)
ch1_i = np.array(ch1_i, dtype=float)
ch1_q = np.array(ch1_q, dtype=float)
times = np.array(times, dtype=float)

N = len(ch0_i)
print(f"Total samples: {N}")
print(f"Time range: {times[0]/1e6:.1f} us - {times[-1]/1e6:.1f} us")

# --- Determine effective sample rate ---
dt_ps = np.median(np.diff(times))  # ps
fs = 1e12 / dt_ps  # Hz
print(f"Sample interval: {dt_ps:.0f} ps  →  Effective fs = {fs/1e6:.2f} MHz")

# --- Remove initial transient (skip first 50 samples where data is settling) ---
skip = 50
ch0_i_a = ch0_i[skip:]
ch0_q_a = ch0_q[skip:]
ch1_i_a = ch1_i[skip:]
ch1_q_a = ch1_q[skip:]
Na = len(ch0_i_a)

# --- De-duplicate held values: extract unique transitions ---
# ch0/ch1 are sample-and-hold; find unique values
def extract_transitions(sig):
    """Extract indices where signal transitions to a new value."""
    idx = [0]
    for i in range(1, len(sig)):
        if sig[i] != sig[i-1]:
            idx.append(i)
    return np.array(idx)

trans_ch0 = extract_transitions(ch0_i_a)
print(f"CH0 transitions: {len(trans_ch0)} (of {Na} samples)")
trans_ch1 = extract_transitions(ch1_i_a)
print(f"CH1 transitions: {len(trans_ch1)} (of {Na} samples)")

# For FFT, use the held-value stream directly (it's equivalent to ZOH reconstruction)
# The spectral content is correct, just with a sinc envelope

# Also extract transition-only samples (actual data updates, removing held duplicates)
def extract_unique_samples(sig_i, sig_q):
    """Extract samples only at transitions (when data actually updates)."""
    ui, uq = [sig_i[0]], [sig_q[0]]
    for k in range(1, len(sig_i)):
        if sig_i[k] != sig_i[k-1] or sig_q[k] != sig_q[k-1]:
            ui.append(sig_i[k])
            uq.append(sig_q[k])
    return np.array(ui), np.array(uq)

ch0_ui, ch0_uq = extract_unique_samples(ch0_i_a, ch0_q_a)
ch1_ui, ch1_uq = extract_unique_samples(ch1_i_a, ch1_q_a)
print(f"CH0 unique samples: {len(ch0_ui)}")
print(f"CH1 unique samples: {len(ch1_ui)}")

# Effective per-channel sample rate after dedup
# ch0 updates every ~2 DATA_CLK periods = ~15.36 MSPS per channel
fs_ch = fs / 2  # ≈ 15.36 MHz (each channel gets every other FIFO read)

# --- Complex IQ signal ---
ch0_cplx = ch0_i_a + 1j * ch0_q_a
ch1_cplx = ch1_i_a + 1j * ch1_q_a

# --- FFT (windowed) ---
win = np.hanning(Na)

def compute_spectrum(sig, win, fs):
    """Compute mag spectrum in dB, return (freq_MHz, mag_dB)"""
    sig_w = sig * win
    S = np.fft.fftshift(np.fft.fft(sig_w))
    mag = np.abs(S)
    mag[mag < 1e-12] = 1e-12
    mag_dB = 20 * np.log10(mag / np.max(mag))
    freqs = np.fft.fftshift(np.fft.fftfreq(len(sig), d=1/fs)) / 1e6
    return freqs, mag_dB

freq0, mag0 = compute_spectrum(ch0_cplx, win, fs)
freq1, mag1 = compute_spectrum(ch1_cplx, win, fs)

# --- Also do FFT on I-only (real spectrum) ---
freq0_r, mag0_r = compute_spectrum(ch0_i_a, win, fs)
freq1_r, mag1_r = compute_spectrum(ch1_i_a, win, fs)

# --- Find peaks (no scipy dependency) ---
def find_top_peaks_simple(mag_dB, freqs, n=5, min_prominence=10):
    """Simple peak finder without scipy."""
    peaks = []
    for i in range(1, len(mag_dB) - 1):
        if mag_dB[i] > mag_dB[i-1] and mag_dB[i] > mag_dB[i+1] and mag_dB[i] > -60:
            peaks.append((freqs[i], mag_dB[i]))
    peaks.sort(key=lambda x: x[1], reverse=True)
    return peaks[:n]

# --- Expected tones ---
# RX1: 500*sin(2*pi*n/64) at 30.72 MSPS → f_tone = 30.72/64 = 0.48 MHz
# RX2: 300*sin(2*pi*n/32) at 30.72 MSPS → f_tone = 30.72/32 = 0.96 MHz
# In complex IQ: sin+j*cos = j*e^{-j*2*pi*f*t}, so peak appears at NEGATIVE freq
f_rx1_expected = 30.72e6 / 64  # 0.48 MHz
f_rx2_expected = 30.72e6 / 32  # 0.96 MHz

# ============================================================
# Method 1: FFT on held-value ZOH stream (sampled at fs=30.72 MHz grid)
# ============================================================
print(f"\n=== Method 1: ZOH stream FFT (fs={fs/1e6:.2f} MHz, N={Na}) ===")
print(f"--- CH0 Complex IQ Spectrum Peaks ---")
peaks0 = find_top_peaks_simple(mag0, freq0, n=5)
for f, m in peaks0:
    print(f"  {f:+8.3f} MHz : {m:+6.1f} dB")

print(f"--- CH1 Complex IQ Spectrum Peaks ---")
peaks1 = find_top_peaks_simple(mag1, freq1, n=5)
for f, m in peaks1:
    print(f"  {f:+8.3f} MHz : {m:+6.1f} dB")

# ============================================================
# Method 2: FFT on unique (transition-only) samples
# These represent actual FIFO data updates with held-duplicates removed.
# The effective sample rate is estimated from transition count/time span.
# ============================================================
def compute_spectrum_unique(si, sq, fs_eff):
    """FFT on unique samples with estimated effective sample rate."""
    N = len(si)
    win = np.hanning(N)
    cplx = (si + 1j * sq) * win
    S = np.fft.fftshift(np.fft.fft(cplx))
    mag = np.abs(S)
    mag[mag < 1e-12] = 1e-12
    mag_dB = 20 * np.log10(mag / np.max(mag))
    freqs = np.fft.fftshift(np.fft.fftfreq(N, d=1/fs_eff)) / 1e6
    return freqs, mag_dB

# Estimate effective sample rate from transition interval
# The time span of the unique samples covers the same duration
time_span_s = (times[-1] - times[skip]) * 1e-12
fs_ch0_eff = len(ch0_ui) / time_span_s
fs_ch1_eff = len(ch1_ui) / time_span_s

print(f"\n=== Method 2: Unique samples FFT ===")
print(f"CH0: {len(ch0_ui)} samples, fs_eff = {fs_ch0_eff/1e6:.2f} MHz")
print(f"CH1: {len(ch1_ui)} samples, fs_eff = {fs_ch1_eff/1e6:.2f} MHz")

freq0u, mag0u = compute_spectrum_unique(ch0_ui, ch0_uq, fs_ch0_eff)
freq1u, mag1u = compute_spectrum_unique(ch1_ui, ch1_uq, fs_ch1_eff)

print(f"--- CH0 Unique-Sample Peaks ---")
peaks0u = find_top_peaks_simple(mag0u, freq0u, n=5)
for f, m in peaks0u:
    print(f"  {f:+8.3f} MHz : {m:+6.1f} dB")

print(f"--- CH1 Unique-Sample Peaks ---")
peaks1u = find_top_peaks_simple(mag1u, freq1u, n=5)
for f, m in peaks1u:
    print(f"  {f:+8.3f} MHz : {m:+6.1f} dB")

# --- Channel identification ---
ch0_dom = abs(peaks0u[0][0]) if peaks0u else 0
ch1_dom = abs(peaks1u[0][0]) if peaks1u else 0
print(f"\n=== Channel Identification ===")
print(f"Expected: RX1→0.48 MHz (amp=500), RX2→0.96 MHz (amp=300)")
print(f"CH0 dominant: {ch0_dom:.3f} MHz → {'RX2(0.96)' if abs(ch0_dom-0.96)<0.1 else 'RX1(0.48)' if abs(ch0_dom-0.48)<0.1 else '??'}")
print(f"CH1 dominant: {ch1_dom:.3f} MHz → {'RX2(0.96)' if abs(ch1_dom-0.96)<0.1 else 'RX1(0.48)' if abs(ch1_dom-0.48)<0.1 else '??'}")
print(f"CH0 max amplitude: {np.max(np.abs(ch0_ui)):.0f}")
print(f"CH1 max amplitude: {np.max(np.abs(ch1_ui)):.0f}")

# --- Plot (4 rows × 2 cols) ---
fig, axes = plt.subplots(4, 2, figsize=(14, 16))
fig.suptitle('ADC_Interface ch0/ch1 Spectrum Analysis\n(ModelSim Sim, RX1=500@fs/64, RX2=300@fs/32)', fontsize=14)

# Row 0: Time domain
ax = axes[0, 0]
t_us = times[skip:] / 1e6
ax.plot(t_us, ch0_i_a, label='CH0 I', alpha=0.7, linewidth=0.6)
ax.plot(t_us, ch0_q_a, label='CH0 Q', alpha=0.7, linewidth=0.6)
ax.set_xlabel('Time (us)')
ax.set_ylabel('Amplitude')
ax.set_title('CH0 Time Domain')
ax.legend(fontsize=8)
ax.grid(True, alpha=0.3)

ax = axes[0, 1]
ax.plot(t_us, ch1_i_a, label='CH1 I', alpha=0.7, linewidth=0.6)
ax.plot(t_us, ch1_q_a, label='CH1 Q', alpha=0.7, linewidth=0.6)
ax.set_xlabel('Time (us)')
ax.set_ylabel('Amplitude')
ax.set_title('CH1 Time Domain')
ax.legend(fontsize=8)
ax.grid(True, alpha=0.3)

# Row 1: ZOH stream complex IQ spectrum
ax = axes[1, 0]
ax.plot(freq0, mag0, linewidth=0.8)
ax.axvline(-f_rx2_expected/1e6, color='r', ls='--', alpha=0.5, label=f'Expected RX2 = -{f_rx2_expected/1e6:.2f} MHz')
ax.axvline(-f_rx1_expected/1e6, color='g', ls='--', alpha=0.5, label=f'Expected RX1 = -{f_rx1_expected/1e6:.2f} MHz')
ax.set_xlabel('Frequency (MHz)')
ax.set_ylabel('Magnitude (dB)')
ax.set_title(f'CH0 IQ Spectrum (ZOH, fs={fs/1e6:.1f} MHz)')
ax.set_ylim([-80, 5])
ax.legend(fontsize=7)
ax.grid(True, alpha=0.3)

ax = axes[1, 1]
ax.plot(freq1, mag1, linewidth=0.8)
ax.axvline(-f_rx2_expected/1e6, color='r', ls='--', alpha=0.5, label=f'Expected RX2')
ax.axvline(-f_rx1_expected/1e6, color='g', ls='--', alpha=0.5, label=f'Expected RX1')
ax.set_xlabel('Frequency (MHz)')
ax.set_ylabel('Magnitude (dB)')
ax.set_title(f'CH1 IQ Spectrum (ZOH, fs={fs/1e6:.1f} MHz)')
ax.set_ylim([-80, 5])
ax.legend(fontsize=7)
ax.grid(True, alpha=0.3)

# Row 2: Unique-sample complex IQ spectrum (key result)
ax = axes[2, 0]
ax.plot(freq0u, mag0u, linewidth=0.8, color='darkorange')
ax.axvline(-f_rx2_expected/1e6, color='r', ls='--', alpha=0.5, label=f'RX2 = -{f_rx2_expected/1e6:.2f} MHz')
ax.axvline(-f_rx1_expected/1e6, color='g', ls='--', alpha=0.5, label=f'RX1 = -{f_rx1_expected/1e6:.2f} MHz')
ax.set_xlabel('Frequency (MHz)')
ax.set_ylabel('Magnitude (dB)')
ax.set_title(f'CH0 IQ Spectrum (Unique, fs_eff={fs_ch0_eff/1e6:.1f} MHz, N={len(ch0_ui)})')
ax.set_ylim([-80, 5])
ax.legend(fontsize=7)
ax.grid(True, alpha=0.3)

ax = axes[2, 1]
ax.plot(freq1u, mag1u, linewidth=0.8, color='darkorange')
ax.axvline(-f_rx2_expected/1e6, color='r', ls='--', alpha=0.5, label=f'RX2')
ax.axvline(-f_rx1_expected/1e6, color='g', ls='--', alpha=0.5, label=f'RX1')
ax.set_xlabel('Frequency (MHz)')
ax.set_ylabel('Magnitude (dB)')
ax.set_title(f'CH1 IQ Spectrum (Unique, fs_eff={fs_ch1_eff/1e6:.1f} MHz, N={len(ch1_ui)})')
ax.set_ylim([-80, 5])
ax.legend(fontsize=7)
ax.grid(True, alpha=0.3)

# Row 3: I-only real spectrum (unique)
freq0ur, mag0ur = compute_spectrum_unique(ch0_ui, np.zeros_like(ch0_ui), fs_ch0_eff)
freq1ur, mag1ur = compute_spectrum_unique(ch1_ui, np.zeros_like(ch1_ui), fs_ch1_eff)

ax = axes[3, 0]
ax.plot(freq0ur, mag0ur, linewidth=0.8, color='green')
ax.set_xlabel('Frequency (MHz)')
ax.set_ylabel('Magnitude (dB)')
ax.set_title('CH0 I-only Spectrum (Unique)')
ax.set_ylim([-80, 5])
ax.grid(True, alpha=0.3)

ax = axes[3, 1]
ax.plot(freq1ur, mag1ur, linewidth=0.8, color='green')
ax.set_xlabel('Frequency (MHz)')
ax.set_ylabel('Magnitude (dB)')
ax.set_title('CH1 I-only Spectrum (Unique)')
ax.set_ylim([-80, 5])
ax.grid(True, alpha=0.3)

plt.tight_layout()
plt.savefig(r'e:\internal\dixinadc\project\sim\msim_fpga_top\msim_real\ch0ch1_spectrum.png', dpi=150)
plt.show()
print("\nPlot saved to ch0ch1_spectrum.png")
