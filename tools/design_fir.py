#!/usr/bin/env python3
"""
Equiripple FIR bandpass design for the SENG 440 filter comparison.

Specs (matched to the 16th-order Bessel BP so the comparison is valid):
  sample rate    fs   = 500 kHz
  passband           = 50 - 75 kHz
  stopband atten     = 160 dB
  transition         = matched to where the Bessel reaches -160 dB
                       (stopband edges at 4 kHz and 121 kHz)

Method: Parks-McClellan (minimax / equiripple) via pm-remez. The bigfloat
option is needed because a 160 dB stopband is ill-conditioned in float64,
which is why scipy.signal.remez fails to converge here.

Install:  pip install pm-remez scipy numpy matplotlib
"""

import numpy as np
from scipy import signal
from pm_remez import remez

# ----------------------------------------------------------------------
# Design parameters
# ----------------------------------------------------------------------
fs     = 500e3            # sample rate (Hz)
f_lo   = 50e3            # passband lower edge (Hz)
f_hi   = 75e3            # passband upper edge (Hz)
center = 62.5e3          # passband center (Hz), used only as a 0 dB reference
N      = 63              # number of taps (odd -> type-I linear phase)

A      = 160.0                  # target stopband attenuation (dB)
ds     = 10 ** (-A / 20)        # stopband ripple (linear)
dp     = 10 ** (0.1 / 20) - 1   # passband ripple ~0.1 dB (linear)

# Parks-McClellan weights each band inversely to its allowed ripple.
# Heavier weight on the stopband forces the 160 dB floor.
w_pass = 1.0
w_stop = dp / ds                # ~1.16e6

# Band edges for a bandpass: [0, stop1, pass_lo, pass_hi, stop2, Nyquist].
# The transition widths (f_lo - s1) and (s2 - f_hi) set the tap count.
s1 = 4e3                 # lower stopband edge (Hz)
s2 = 121e3               # upper stopband edge (Hz)
bands   = [0, s1, f_lo, f_hi, s2, fs / 2]
desired = [0, 1, 0]                 # stop, pass, stop
weight  = [w_stop, w_pass, w_stop]

# ----------------------------------------------------------------------
# Design
# ----------------------------------------------------------------------
design = remez(N, bands, desired, weight=weight, fs=fs,
               maxiter=80, bigfloat=True)
h = np.asarray(design.impulse_response, dtype=np.float64)   # the taps

# ----------------------------------------------------------------------
# Verify against the spec
# ----------------------------------------------------------------------
w, H = signal.freqz(h, worN=60000, fs=fs)
mag = 20 * np.log10(np.abs(H) + 1e-300)
mag -= mag[np.argmin(np.abs(w - center))]      # normalise passband to 0 dB

stop = (w < s1) | (w > s2)
pb   = (w >= f_lo) & (w <= f_hi)
worst_stop = mag[stop].max()
pb_ripple  = mag[pb].max() - mag[pb].min()

print(f"taps                 : {N}")
print(f"passband ripple      : {pb_ripple:.3f} dB")
print(f"worst-case stopband  : {worst_stop:.1f} dB (target {-A:.0f})")
print(f"group delay          : {(N-1)//2} samples = {(N-1)/2/fs*1e6:.0f} us")
print(f"unique taps (symmetry): {(N+1)//2}")
print(f"sum(h) [DC gain]     : {h.sum():.2e}  (~0 for a bandpass)")

# ----------------------------------------------------------------------
# Export: plain text + C header (float and Q31 fixed point)
# ----------------------------------------------------------------------
np.savetxt('fir_taps.txt', h, fmt='%.18e')

q31 = np.clip(np.round(h * (2**31 - 1)), -(2**31), 2**31 - 1).astype(np.int64)
with open('fir_taps.h', 'w') as f:
    f.write("/* Equiripple FIR bandpass, 50-75 kHz, fs=500 kHz, ~160 dB stop.\n")
    f.write(f" * {N} taps, linear phase (symmetric). "
            f"Group delay = {(N-1)//2} samples. */\n\n")
    f.write(f"#define FIR_NTAPS {N}\n\n")
    f.write("static const float fir_coeffs_f32[FIR_NTAPS] = {\n")
    for i in range(0, N, 4):
        f.write("    " + ", ".join(f"{c:+.9e}f" for c in h[i:i+4]) + ",\n")
    f.write("};\n\n")
    f.write("static const int32_t fir_coeffs_q31[FIR_NTAPS] = {\n")
    for i in range(0, N, 4):
        f.write("    " + ", ".join(f"{int(c):d}" for c in q31[i:i+4]) + ",\n")
    f.write("};\n")

print("wrote fir_taps.txt and fir_taps.h")
