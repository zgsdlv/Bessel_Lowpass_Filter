# SENG 440 Final Project — Linear-Phase FIR Bandpass Filter

A 63-tap fixed-point FIR bandpass filter for a 32-bit ARM Cortex-A7, optimized
in four steps and measured at each step.

| Property | Value |
|---|---|
| Type | Bandpass, linear phase |
| Passband | 50 kHz to 75 kHz |
| Sampling rate | 500 kHz |
| Taps | 63, symmetric (Type I) |
| Design method | Parks-McClellan equiripple |
| Stopband | -165 dB (target -160) |
| Group delay | 31 samples (62 µs), constant |
| Coefficients | 32-bit signed, Q1.31 |
| Samples | 16-bit signed, Q1.15 |
| Accumulator | 64-bit signed |
| Target | ARM Cortex-A7 |

## The FIR files

Each optimization is a separate file and adds one change to the one before it.
All five compute the same filter and produce **bit-identical output**, verified
on the target processor.

| File | Change added |
|---|---|
| `FIR_float_baseline.c` | floating-point reference |
| `FIR_Fixedpoint_baseline.c` | fixed point, structured after the course slides example |
| `FIR_opt1_single_shift.c` | shift once at the end instead of once per coefficient |
| `FIR_opt2_symmetry.c` | fold the symmetric coefficients, 63 multiplies to 32 |
| `FIR_opt3_padded.c` | 62 zeros of history, removes the bounds tests |
| `FIR_opt4_neon.c` | hand-written NEON intrinsics |

## Building

Every version builds for the target:

```sh
arm-none-linux-gnueabihf-gcc -O2 -mcpu=cortex-a7 -marm FIR_opt4_neon.c -o filter -lm
qemu-arm ./filter
```

`-mcpu=cortex-a7` sets the architecture as well as the scheduling model, and
implies `-mfpu=neon`. `-mtune=cortex-a7` would set only the scheduling model
and leave the architecture at the toolchain default, which is a different
instruction set. `-marm` selects ARM mode rather than Thumb-2.

The first four versions also build with the host compiler, which is convenient
for checking output without the emulator:

```sh
gcc -Wall -Wextra -O2 FIR_opt3_padded.c -o filter -lm
```

`FIR_opt4_neon.c` is the exception. It includes `<arm_neon.h>` and uses NEON
intrinsics directly, so it builds only for the target. There is no scalar
fallback, because the Cortex-A7 always has NEON and a fallback path would be
code that never runs on the hardware.

## Results

ARM instructions per filter pass, 128 output samples, printing suppressed.

| Version | `-O0` | `-O2` | `-O3` |
|---|---|---|---|
| baseline | 283,292 | 63,427 | 63,427 |
| opt1 single shift | 253,633 | 33,190 | 19,800 |
| opt2 symmetry | 288,171 | 98,593 | 96,533 |
| opt3 padded | 202,510 | 30,855 | 15,683 |
| **opt4 NEON** | **124,174** | **16,654** | **11,852** |

Best is 92.6 instructions per output sample, 5.35x faster than the baseline at
the same optimization level and 23.90x faster than the baseline with no flags.

Note that opt2 is slower than the version before it. Folding the coefficients
halves the multiplications but adds two bounds tests to the inner loop, and
those tests stop the compiler vectorizing. opt3 removes the tests and the
vectorization returns.

## Assembly

`asm/` holds the generated assembly for all five versions at `-O0`, `-O2` and
`-O3`, fifteen files, built with the flags above. These are what the
Optimization section of the report refers to. Regenerate with:

```sh
for f in FIR_*.c; do
  for O in O0 O2 O3; do
    arm-none-linux-gnueabihf-gcc -$O -mcpu=cortex-a7 -marm -S $f \
        -o "asm/$(basename ${f#FIR_} .c)_$O.s"
  done
done
```

The two comparisons the report draws from these files are that the baseline
never vectorizes, because the shift inside the loop prevents it, and that the
compiler reverses the sample order with six `vtbl.8` byte lookups where the
hand-written version uses one `vrev64`.

## Measuring

Valgrind runs only binaries built for the host architecture, so its Callgrind
tool cannot profile an ARM binary on an x86 machine, and running Callgrind on
the emulator measures the emulator rather than the filter. `tools/count_arm_instructions.py`
recovers exact guest instruction counts from the emulator's trace output
instead. The method and its limits are documented in the script header.

```sh
arm-none-linux-gnueabihf-gcc -O2 -mcpu=cortex-a7 -marm -static prog.c -o prog -lm
qemu-arm -d in_asm,exec,nochain -D trace.log ./prog > /dev/null
./tools/count_arm_instructions.py trace.log ./prog
```

Two precautions matter. Suppress the per-sample printing, which otherwise costs
far more than the filter. Build at two different repeat counts and subtract, to
remove process startup and test-signal generation.

## Scripts

| Script | Purpose |
|---|---|
| `tools/design_fir.py` | designs the filter, Parks-McClellan via `pm-remez` |
| `tools/count_arm_instructions.py` | exact guest ARM instruction counts from a qemu trace |
| `tools/compare_outputs.py` | fixed-point output against a double-precision reference |
| `tools/response_data.py` | magnitude response, group delay, wordlength comparison |

`tools/design_fir.py` is the one that produced the coefficients. It targets a 160 dB
stopband, with the band edges placed where the Bessel design reaches the same
attenuation so that the two filters are held to one requirement and the tap
count is what it costs to meet it. `scipy.signal.remez` will not converge at
that attenuation, so `pm-remez` is used with extended precision.

The other three generate data for the report. They write into `data/`, which
the plots read. Each script header documents its method and its limits.

```sh
pip install pm-remez scipy numpy
./tools/design_fir.py           # regenerates the coefficients
./tools/response_data.py        # response, group delay, wordlength data
./tools/compare_outputs.py      # output vs double-precision reference
```

## Generated data

`data/` holds the numbers the report plots, regenerated by the scripts above.

| File | Contents |
|---|---|
| `response.dat` | magnitude response in dB |
| `groupdelay.dat` | group delay in samples |
| `wordlength.dat` | response at 16-bit and 32-bit coefficients |
| `output_comparison.dat` | input, reference, fixed-point output, error |

## Coefficients

| File | Purpose |
|---|---|
| `FIR_coefficients.txt` | as designed, full precision |
| `fir_coefficients_q31.h` | quantized to Q1.31, scaled by `2^31 - 1` |

The same values are also written inline in each `.c` file so every version
builds standalone. Nineteen digits per tap are stored, of which about nine
survive quantization to Q1.31, so the extra digits describe differences no
32-bit format can represent.

## The report

Written in LaTeX and kept on Overleaf, so it is not in this repository. The
plots in it read the `.dat` files produced by the scripts above, so those need
regenerating and uploading if the coefficients or measurements change.
