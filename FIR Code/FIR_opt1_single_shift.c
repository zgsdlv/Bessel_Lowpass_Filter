// FIR_opt1_single_shift.c
//
// Optimization 1: shift once at the end instead of once per coefficient.
//
// The baseline shifts and rounds every product before adding it, which is
// what the slides do. That costs a shift and an add per coefficient, so 63
// of each per output sample, and it rounds 63 times instead of once.
//
// Here the products are added up at full size in a long long and the shift
// happens once, after the loop. The result is more accurate and the inner
// loop is shorter.

// Build:
//   gcc -Wall -Wextra -O2 FIR_opt1_single_shift.c -o FIR_opt1_single_shift -lm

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
    long long sum; // running total, kept at full size until the end
    register int i, k;

    filter_init(X, Y);

    for (i = 0; i < LEN; i++)
    {
        sum = 0;
        for (k = 0; k < TAPS && k <= i; k++)
        {
            // No shift here. The products just add up.
            sum = sum + (long long)C[k] * (long long)X[i - k];
        }

        // One shift for the whole sum, rounded the same way as before.
        Y[i] = (short int)((sum + (1LL << 30)) >> 31);

        printf("Y[%2d] = %+6hi = %04hX ....... x[%2d] = %8.5f \n",
               i, Y[i], Y[i], i, ((float)X[i]) / 32768);
    }

    return 0;
}
