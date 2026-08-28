// FIR_Fixedpoint_baseline.c
//
// Fixed-point FIR bandpass filter, 63 taps, running at 500 kHz.
// The passband is 50 kHz to 75 kHz.

// Build:
//   gcc -Wall -Wextra -O2 FIR_Fixedpoint_baseline.c -o FIR_Fixedpoint_baseline -lm

#include <stdio.h>
#include <math.h>

#define TAPS 63        // number of filter coefficients
#define LEN 128        // how many samples we run through the filter
#define FS 500000.0    // sampling rate in Hz

short int X[LEN], Y[LEN];

// The filter coefficients.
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
    register int i; 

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
    long long tmp; // one coefficient multiplied by one sample
    int sum;       // running total for the output sample being worked out
    register int i, k;

    filter_init(X, Y);

    for (i = 0; i < LEN; i++)
    {
        sum = 0;
        for (k = 0; k < TAPS && k <= i; k++)
        {
            tmp = ((long long)C[k] * (long long)X[i - k] + (1LL << 30)) >> 31;
            sum = sum + (int)tmp;
        }

        Y[i] = (short int)sum;

        printf("Y[%2d] = %+6hi = %04hX ....... x[%2d] = %8.5f \n",
               i, Y[i], Y[i], i, ((float)X[i]) / 32768);
    }

    return 0;
}
