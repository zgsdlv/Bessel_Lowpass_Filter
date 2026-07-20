#include <stdio.h>

short int X[128], Y[128];

void filter_init(short int *X, short int *Y)
{
    register int i; // loop counter

    X[0] = X[1] = (short int)0x8001; /* -32767   */
    for (i = 2; i < 100; i++)
        X[i] = (short int)0x7FFF;    /* +32767   */
    Y[0] = Y[1] = (short int)0x8001; /* -32767*/
}

void main(void)
{
    const short int C0 = 0x10C8;
    const short int C1 = 0x2190;
    const short int C2 = 0x10C8;
    const short int C3 = 0x5FB7;
    const short int C4 = 0xDD28;

    int tmp_0, tmp_1, tmp_2, tmp_3, tmp_4;
    register int i;

    filter_init(X, Y);

    printf("Y[ 0] = %+6hi = %04hX ....... x[0] = %8.5f\n",
           Y[0], Y[0], ((float)X[0]) / 32768);
    printf("Y[ 1] = %+6hi = %04hX ....... x[0] = %8.5f\n",
           Y[1], Y[1], ((float)X[1]) / 32768);

    for (i = 2; i < 100; i++)
    {
        tmp_0 = ((int)C0 * (int)X[i] + (1 << 14)) >> 15;
        tmp_1 = ((int)C1 * (int)X[i - 1] + (1 << 14)) >> 15;
        tmp_2 = ((int)C2 * (int)X[i - 2] + (1 << 14)) >> 15;

        tmp_3 = ((int)C3 * (int)Y[i - 1] + (1 << 14)) >> 15;
        tmp_4 = ((int)C4 * (int)Y[i - 2] + (1 << 14)) >> 15;

        Y[i] = (short int)(tmp_0 + tmp_1 + tmp_2 + tmp_3 + tmp_4);

        printf("Y[%2d] = %+6hi = %04hX ....... x[%2d] = %8.5f \n",
               i, Y[i], Y[i], i, ((float)X[i]) / 32768);
    }
}
