// FIR_opt3_padded.c
//
// Optimization 3: put 62 zeros in front of the signal so the bounds tests go.
//
// Optimization 2 had to test both samples of every pair, because on the first
// 62 output samples the filter does not have 63 samples of history yet. That
// is 62 tests per output sample, and it stops the compiler turning the loop
// into NEON instructions.
//
// Storing the missing history as 62 zeros ahead of the signal fixes it. The
// samples the filter would have read before the start of the array are now
// really there and really zero, so the tests are not needed and the loop runs
// a fixed 31 times with nothing to check.
//
// This is also how the filter would work on the real hardware. A filter
// running on live samples keeps a delay line that starts out full of zeros,
// rather than treating the first samples as a special case.

// Build:
//   gcc -Wall -Wextra -O2 FIR_opt3_padded.c -o FIR_opt3_padded -lm

#include <stdio.h>
#include <math.h>

#define TAPS 63          // number of filter coefficients
#define LEN 128          // how many samples we run through the filter
#define HIST (TAPS - 1)  // 62 zeros of history in front of the signal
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
    long long sum; // running total, kept at full size until the end
    int pair;      // the two samples that share a coefficient, added together
    register int i, k;

    filter_init(X, Y);

    for (i = 0; i < LEN; i++)
    {
        sum = 0;

        // 31 pairs. No tests now, because every sample the loop asks for is
        // really in the array.
        for (k = 0; k < TAPS / 2; k++)
        {
            pair = X[HIST + i - k] + X[HIST + i - (TAPS - 1 - k)];

            sum = sum + (long long)C[k] * pair;
        }

        // The middle coefficient has no partner, so it is done on its own.
        sum = sum + (long long)C[TAPS / 2] * X[HIST + i - TAPS / 2];

        Y[i] = (short int)((sum + (1LL << 30)) >> 31);

        printf("Y[%2d] = %+6hi = %04hX ....... x[%2d] = %8.5f \n",
               i, Y[i], Y[i], i, ((float)X[HIST + i]) / 32768);
    }

    return 0;
}
