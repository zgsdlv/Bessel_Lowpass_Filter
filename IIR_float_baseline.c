#include <stdio.h>

// ============================================================
// Coefficients from MATLAB bessel_BP_16 design output.
// Format per row: [b0, b1, b2, a0, a1, a2]
// Overall cascade gain is baked into section 0's numerator.
// ============================================================

// High-Pass Bessel coefficients (4 sections)
double sos_hp[4][6] = {
    {5.96997463e-05, -1.19138731e-04, 5.94389845e-05, 1.00000000e+00, -9.86700185e-01, 2.46813350e-01},
    {1.00000000e+00, -2.00795456e+00, 1.00797410e+00, 1.00000000e+00, -1.04630956e+00, 3.04264552e-01},
    {1.00000000e+00, -2.00190602e+00, 1.00192539e+00, 1.00000000e+00, -1.17813948e+00, 4.29964055e-01},
    {1.00000000e+00, -1.99450730e+00, 9.94526467e-01, 1.00000000e+00, -1.41675350e+00, 6.52776213e-01}
};

// Low-Pass Bessel coefficients (4 sections)
double sos_lp[4][6] = {
    {1.00000000e+00, 1.97781779e+00, 9.77817788e-01, 1.00000000e+00, -7.93727284e-01, 1.61735818e-01},
    {1.00000000e+00, 2.04095425e+00, 1.04174400e+00, 1.00000000e+00, -8.00964934e-01, 2.00735825e-01},
    {1.00000000e+00, 2.00942362e+00, 1.00993313e+00, 1.00000000e+00, -8.14884664e-01, 2.93460020e-01},
    {1.00000000e+00, 1.97180434e+00, 9.72301637e-01, 1.00000000e+00, -8.31051247e-01, 4.93685408e-01}
};

// 8th-order High-Pass Bessel filter (4 cascaded second-order sections)
double highpass_bessel(double x, double state_hp[4][2])
{
    double y = x;

    for (int i = 0; i < 4; i++) {
        double b0 = sos_hp[i][0], b1 = sos_hp[i][1], b2 = sos_hp[i][2];
        double a0 = sos_hp[i][3], a1 = sos_hp[i][4], a2 = sos_hp[i][5];

        // Direct Form II
        double w = y - (a1/a0)*state_hp[i][0] - (a2/a0)*state_hp[i][1];
        double y_out = (b0/a0)*w + (b1/a0)*state_hp[i][0] + (b2/a0)*state_hp[i][1];

        // Update state
        state_hp[i][1] = state_hp[i][0];
        state_hp[i][0] = w;

        y = y_out;
    }

    return y;
}

// 8th-order Low-Pass Bessel filter (4 cascaded second-order sections)
double lowpass_bessel(double x, double state_lp[4][2])
{
    double y = x;

    for (int i = 0; i < 4; i++) {
        double b0 = sos_lp[i][0], b1 = sos_lp[i][1], b2 = sos_lp[i][2];
        double a0 = sos_lp[i][3], a1 = sos_lp[i][4], a2 = sos_lp[i][5];

        // Direct Form II
        double w = y - (a1/a0)*state_lp[i][0] - (a2/a0)*state_lp[i][1];
        double y_out = (b0/a0)*w + (b1/a0)*state_lp[i][0] + (b2/a0)*state_lp[i][1];

        // Update state
        state_lp[i][1] = state_lp[i][0];
        state_lp[i][0] = w;

        y = y_out;
    }

    return y;
}

int main(void)
{
    double state_hp[4][2] = {0};
    double state_lp[4][2] = {0};

    // Impulse response: 1000 samples
    for (int n = 0; n < 1000; n++) {
        double x = (n == 0) ? 1.0 : 0.0;   // Impulse at n=0

        double y_hp = highpass_bessel(x, state_hp);
        double y    = lowpass_bessel(y_hp, state_lp);

        printf("%.10e\n", y);
    }

    return 0;
}