#!/usr/bin/env python3
"""
Generate the frequency-domain data files the report plots.

Writes three files into Documentation/data/:

  response.dat        magnitude response of the implemented filter, in dB
  groupdelay.dat      group delay in samples across the band
  wordlength.dat      magnitude response at 16-bit and at 32-bit coefficients

Everything is computed from FIR_coefficients.txt, the same file the C code is
built from, so the plots describe the filter as implemented rather than the
filter as designed.
"""

import os

import numpy as np
from scipy import signal

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUTDIR = os.path.join(ROOT, "data")

FS = 500e3
CENTRE = 62.5e3
NPTS = 3000          # enough to show the stopband ripple without bloating the pdf


def magnitude_db(h, w):
    """Magnitude response in dB, normalised to 0 dB at the passband centre."""
    _, H = signal.freqz(h, worN=w, fs=FS)
    mag = 20 * np.log10(np.abs(H) + 1e-300)
    _, Hc = signal.freqz(h, worN=[CENTRE], fs=FS)
    return mag - 20 * np.log10(np.abs(Hc[0]))


def main():
    os.makedirs(OUTDIR, exist_ok=True)
    h = np.loadtxt(os.path.join(ROOT, "FIR_coefficients.txt"))
    w = np.linspace(0, FS / 2, NPTS)

    # 1. magnitude response ------------------------------------------------
    mag = magnitude_db(h, w)
    with open(os.path.join(OUTDIR, "response.dat"), "w") as f:
        f.write("freq_khz mag_db\n")
        for fr, m in zip(w, mag):
            f.write("%.4f %.4f\n" % (fr / 1e3, max(m, -220.0)))   # floor for plotting

    # 2. group delay -------------------------------------------------------
    wg, gd = signal.group_delay((h, 1), w=w, fs=FS)

    # Group delay is not meaningful where the response passes through a null,
    # because the phase is undefined there and the numerical derivative spikes.
    # Those points are omitted rather than plotted as spurious excursions.
    valid = mag > -120.0
    with open(os.path.join(OUTDIR, "groupdelay.dat"), "w") as f:
        f.write("freq_khz delay_samples\n")
        for fr, d, ok in zip(wg, gd, valid):
            if ok:
                f.write("%.4f %.4f\n" % (fr / 1e3, d))

    # 3. coefficient wordlength comparison ---------------------------------
    q15 = np.round(h * (2**15 - 1)) / (2**15 - 1)
    q31 = np.round(h * (2**31 - 1)) / (2**31 - 1)
    m15, m31 = magnitude_db(q15, w), magnitude_db(q31, w)
    with open(os.path.join(OUTDIR, "wordlength.dat"), "w") as f:
        f.write("freq_khz q15_db q31_db\n")
        for fr, a, b in zip(w, m15, m31):
            f.write("%.4f %.4f %.4f\n" % (fr / 1e3, max(a, -220.0), max(b, -220.0)))

    # report what the plots will show
    stop = (w < 4e3) | (w > 121e3)
    band = (w >= 50e3) & (w <= 75e3)
    print("magnitude response")
    print("  passband ripple      : %.3f dB" % (mag[band].max() - mag[band].min()))
    print("  worst-case stopband  : %.1f dB" % mag[stop].max())
    print("group delay across 50-75 kHz")
    inb = (wg >= 50e3) & (wg <= 75e3)
    print("  min %.4f, max %.4f samples (flat at 31)" % (gd[inb].min(), gd[inb].max()))
    print("coefficient wordlength, worst-case stopband")
    print("  16-bit Q1.15 : %.1f dB" % m15[stop].max())
    print("  32-bit Q1.31 : %.1f dB" % m31[stop].max())
    print("\nwrote response.dat, groupdelay.dat, wordlength.dat")


if __name__ == "__main__":
    main()
