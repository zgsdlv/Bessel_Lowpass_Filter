// FIR_opt2_symmetry.c
//
// Optimization 2: use the symmetry of the coefficients to halve the multiplies.
//
// The coefficient list reads the same forwards and backwards, so C[k] and
// C[62-k] are the same number. That means two of the products in every output
// sample always share a coefficient:
//
//     C[k]*X[i-k] + C[62-k]*X[i-62+k]  =  C[k] * (X[i-k] + X[i-62+k])
//
// Adding the two samples first and multiplying once turns 63 multiplies into
// 31 pairs plus the middle coefficient, so 32 in total. The number of adds
// does not change, 31 of them just move from the running total to the samples.
//
// This only works because the coefficients are symmetric, which is the same
// property that gives the filter its constant delay.

// Build:
//   gcc -Wall -Wextra -O2 FIR_opt2_symmetry.c -o FIR_opt2_symmetry -lm

#include <stdio.h>
#include <math.h>

#define TAPS 63        // number of filter coefficients
#define LEN 128        // how many samples we run through the filter
#define FS 500000.0    // sampling rate in Hz

short int X[LEN], Y[LEN];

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

    // Build the test signal. It is two sine waves added together. One at
    // 62.5 kHz sits inside the passband and should come through. One at
    // 150 kHz sits well outside it and should be removed. Comparing the
    // input and output columns of the printout shows whether that happened.

    for (i = 0; i < LEN; i++)
    {
        double t = (double)i / FS;
        double s = 0.25 * sin(2.0 * M_PI * 62500.0 * t) +
                   0.25 * sin(2.0 * M_PI * 150000.0 * t);

        X[i] = (short int)(s * 32767.0);
        Y[i] = 0;
    }
}

int main(void)
{
    long long sum;  // running total, kept at full size until the end
    long long pair; // the two samples that share a coefficient, added together
    int newer, older;
    register int i, k;

    filter_init(X, Y);

    for (i = 0; i < LEN; i++)
    {
        sum = 0;

        // 31 pairs, one multiply each instead of two.
        for (k = 0; k < TAPS / 2; k++)
        {
            newer = i - k;
            older = i - (TAPS - 1 - k);

            // Samples from before the start of the array count as zero, the
            // same as the k <= i test did in the baseline.
            pair = 0;
            if (newer >= 0)
                pair = pair + X[newer];
            if (older >= 0)
                pair = pair + X[older];

            sum = sum + (long long)C[k] * pair;
        }

        // The middle coefficient has no partner, so it is done on its own.
        if (i - TAPS / 2 >= 0)
            sum = sum + (long long)C[TAPS / 2] * X[i - TAPS / 2];

        Y[i] = (short int)((sum + (1LL << 30)) >> 31);

        printf("Y[%2d] = %+6hi = %04hX ....... x[%2d] = %8.5f \n",
               i, Y[i], Y[i], i, ((float)X[i]) / 32768);
    }

    return 0;
}
