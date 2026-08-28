#!/usr/bin/env python3
"""
Compare the fixed-point filter output against a double-precision reference.

Builds and runs one of the fixed-point programs, computes the same filter in
double precision from the unquantized coefficients, and writes a data file the
report plots with pgfplots.

The reference is computed here rather than taken from FIR_float_baseline.c
because that program stores its coefficients in `float`, which is less precise
than the Q1.31 fixed-point format it would be used to judge. A reference has to
be more accurate than the thing it measures.

Usage:
    ./tools/compare_outputs.py [source.c]        default FIR_opt4_neon.c

Writes Documentation/data/output_comparison.dat with columns:
    n   input   reference   fixed   error
"""

import os
import re
import subprocess
import sys

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "data", "output_comparison.dat")

FS = 500000.0
LEN = 128


CC = os.environ.get(
    "ARM_CC",
    "/home/zgsdlv/toolchains/arm-gnu-toolchain-14.2.rel1-x86_64-arm-none-linux-gnueabihf"
    "/bin/arm-none-linux-gnueabihf-gcc",
)


def run_fixed(source):
    """Cross-compile for the target and run under qemu, returning the output.

    The target toolchain is used rather than the host compiler because the NEON
    version does not build for x86. Running the code that actually ships is also
    the more meaningful check.
    """
    exe = "/tmp/fir_compare_build"
    subprocess.run([CC, "-O2", "-mcpu=cortex-a7", "-marm", "-static",
                    os.path.join(ROOT, source), "-o", exe, "-lm"], check=True)
    text = subprocess.run(["qemu-arm", exe],
                          capture_output=True, text=True, check=True).stdout
    return np.array([int(m) for m in
                     re.findall(r"^Y\[\s*\d+\]\s*=\s*([+-]?\d+)", text, re.M)])


def reference(coeff_file):
    """The same filter in double precision, from the unquantized coefficients."""
    h = np.loadtxt(coeff_file)
    n = np.arange(LEN)
    t = n / FS
    x = 0.25 * np.sin(2 * np.pi * 62500.0 * t) + 0.25 * np.sin(2 * np.pi * 150000.0 * t)

    # quantize the input the same way the C code does, so only the filter
    # arithmetic differs between the two
    xq = np.round(x * 32767.0).astype(int) / 32768.0

    y = np.array([sum(h[k] * xq[i - k] for k in range(min(len(h), i + 1)))
                  for i in range(LEN)])
    return xq, y


def main():
    source = sys.argv[1] if len(sys.argv) > 1 else "FIR_opt4_neon.c"

    fixed = run_fixed(source) / 32768.0
    inp, ref = reference(os.path.join(ROOT, "FIR_coefficients.txt"))
    err = fixed - ref

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w") as f:
        f.write("n input reference fixed error\n")
        for i in range(LEN):
            f.write("%d %.9f %.9f %.9f %.3e\n"
                    % (i, inp[i], ref[i], fixed[i], err[i]))

    steady = slice(70, LEN)
    print("wrote %s" % OUT)
    print("  source                  : %s" % source)
    print("  max error, whole record : %.3e" % np.abs(err).max())
    print("  max error, steady state : %.3e" % np.abs(err[steady]).max())
    print("  output amplitude        : fixed %.5f, reference %.5f"
          % (np.abs(fixed[steady]).max(), np.abs(ref[steady]).max()))


if __name__ == "__main__":
    main()
