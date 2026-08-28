// FIR_opt4_neon.c
//
// Optimization 4: write the NEON instructions by hand.
//
// The compiler already turns the loop in optimization 3 into NEON, so this is
// not about reaching NEON for the first time. It is about reaching it more
// cheaply.
//
// The two samples that share a coefficient sit on opposite sides of the delay
// line. As k counts up, one of them moves forward through memory and the other
// moves backward. NEON loads run forward only, so one of the two has to be
// turned around in the register after it is loaded.
//
// The compiler does that with six vtbl.8 instructions per block, which is a
// byte by byte table lookup and a slow way to reverse four numbers. Written by
// hand it is one vrev64 instruction, because vrev64 on four 16-bit values
// reverses exactly the four we have.
//
// The rest is the same work as before, just spelled out:
//   vld1_s16   load 4 samples
//   vrev64_s16 turn one of the two groups around
//   vaddl_s16  add the pairs and widen to 32 bits, in one instruction
//   vmlal_s32  multiply by the coefficients and add into a 64-bit total
//
// Four pairs are done per turn of the loop, so 7 turns cover 28 of the 31
// pairs. The last 3 pairs and the middle coefficient are done normally.

// Build:
//   arm-none-linux-gnueabihf-gcc -O2 -mcpu=cortex-a7 -marm FIR_opt4_neon.c -o FIR_opt4_neon -lm

#include <stdio.h>
#include <math.h>

#include <arm_neon.h>

#define TAPS 63          // number of filter coefficients
#define LEN 128          // how many samples we run through the filter
#define HIST (TAPS - 1)  // 62 zeros of history in front of the signal
#define PAIRS (TAPS / 2) // 31 pairs of matching coefficients
#define FS 500000.0      // sampling rate in Hz

short int X[HIST + LEN], Y[LEN];

// The filter coefficients.
//
// The coefficients are multiplied by (2^31 - 1) and rounded, matching
// tools/design_fir.py which generated them.
const int C[TAPS] = {
    7748, 73399, 349408, 1082463,
    2362716, 3618391, 3340231, -147851,
    -6761773, -13197424, -14440586, -8490922,
    -45977, 2581995, -2951945, -6647004,
    6286445, 36974201, 63373259, 57041213,
    15808406, -24098848, -21057872, 18749939,
    29093426, -55447619, -213049561, -317463426,
    -233127427, 49495905, 370813503, 511751167,
    370813503, 49495905, -233127427, -317463426,
    -213049561, -55447619, 29093426, 18749939,
    -21057872, -24098848, 15808406, 57041213,
    63373259, 36974201, 6286445, -6647004,
    -2951945, 2581995, -45977, -8490922,
    -14440586, -13197424, -6761773, -147851,
    3340231, 3618391, 2362716, 1082463,
    349408, 73399, 7748};

void filter_init(short int *X, short int *Y)
{
    register int i; // loop counter

    // The 62 slots in front of the signal are the history the filter would
    // have had if it were already running. They are all zero.
    for (i = 0; i < HIST; i++)
        X[i] = 0;

    // Build the test signal. It is two sine waves added together. One at
    // 62.5 kHz sits inside the passband and should come through. One at
    // 150 kHz sits well outside it and should be removed. Comparing the
    // input and output columns of the printout shows whether that happened.

    for (i = 0; i < LEN; i++)
    {
        double t = (double)i / FS;
        double s = 0.25 * sin(2.0 * M_PI * 62500.0 * t) +
                   0.25 * sin(2.0 * M_PI * 150000.0 * t);

        X[HIST + i] = (short int)(s * 32767.0);
        Y[i] = 0;
    }
}

int main(void)
{
    long long sum;
    int pair;
    register int i, k;

    filter_init(X, Y);

    for (i = 0; i < LEN; i++)
    {
        // Two running totals so the processor can work on both at once
        // instead of waiting for one to finish.
        int64x2_t acc0 = vdupq_n_s64(0);
        int64x2_t acc1 = vdupq_n_s64(0);
        int64x2_t both;

        for (k = 0; k + 4 <= PAIRS; k += 4)
        {
            // The older four samples. These sit in memory in the order we
            // want them, so a plain load is enough.
            int16x4_t older = vld1_s16(&X[HIST + i - (TAPS - 1) + k]);

            // The newer four samples. These are in memory back to front for
            // our purposes, so load them and turn them around.
            int16x4_t newer = vrev64_s16(vld1_s16(&X[HIST + i - k - 3]));

            // Add each pair and widen to 32 bits in one instruction.
            int32x4_t pairs = vaddl_s16(newer, older);

            // The four coefficients that go with these four pairs.
            int32x4_t coeff = vld1q_s32(&C[k]);

            // Multiply and add into the 64-bit totals, two lanes at a time.
            acc0 = vmlal_s32(acc0, vget_low_s32(coeff), vget_low_s32(pairs));
            acc1 = vmlal_s32(acc1, vget_high_s32(coeff), vget_high_s32(pairs));
        }

        // Add the two running totals together, then the two halves of that.
        both = vaddq_s64(acc0, acc1);
        sum = vgetq_lane_s64(both, 0) + vgetq_lane_s64(both, 1);

        // Whatever pairs are left over after the groups of four.
        for (; k < PAIRS; k++)
        {
            pair = X[HIST + i - k] + X[HIST + i - (TAPS - 1 - k)];
            sum = sum + (long long)C[k] * pair;
        }

        // The middle coefficient has no partner, so it is done on its own.
        sum = sum + (long long)C[PAIRS] * X[HIST + i - PAIRS];

        Y[i] = (short int)((sum + (1LL << 30)) >> 31);

        printf("Y[%2d] = %+6hi = %04hX ....... x[%2d] = %8.5f \n",
               i, Y[i], Y[i], i, ((float)X[HIST + i]) / 32768);
    }

    return 0;
}
