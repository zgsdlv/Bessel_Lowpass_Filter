#include <stdio.h>
#include <stdint.h>

#include "biquads_q31_generated.h"

short int X[255], Y[255];

void filter_init(short int *X, short int *Y)
{
    register int i; // loop counter

    X[0] = X[1] = 0;

    for (i = 2; i < 250; i++)
    {
        X[i] = 0x7FFF;
    }
    Y[0] = Y[1] = (short int)0x8001; /* -32767*/
}

typedef struct
{
    int32_t b0, b1, b2;
    int32_t a1, a2;
    int32_t x1, x2;
    int32_t y1, y2;
} biQuadFilter_t;

static int32_t sat_q31(int64_t value)
{
    if (value > INT32_MAX)
    {
        return INT32_MAX;
    }
    if (value < INT32_MIN)
    {
        return INT32_MIN;
    }
    return (int32_t)value;
}

void biQuadFilter_Init(biQuadFilter_t *filter, const int32_t coefficients[5])
{
    filter->b0 = coefficients[0];
    filter->b1 = coefficients[1];
    filter->b2 = coefficients[2];
    filter->a1 = coefficients[3];
    filter->a2 = coefficients[4];

    filter->x1 = 0;
    filter->x2 = 0;
    filter->y1 = 0;
    filter->y2 = 0;
}

int32_t biQuadFilter_Process(biQuadFilter_t *filter, int32_t input)
{
    /*
     * The coefficients are Q1.31 values pre-divided by two. The products
     * remain in the 64-bit accumulator until the common scale is removed.
     */
    int64_t accumulator = 0;

    accumulator += (int64_t)filter->b0 * input;
    accumulator += (int64_t)filter->b1 * filter->x1;
    accumulator += (int64_t)filter->b2 * filter->x2;
    accumulator -= (int64_t)filter->a1 * filter->y1;
    accumulator -= (int64_t)filter->a2 * filter->y2;

    /*
     * A normal Q1.31 product uses a 31-bit shift. Shifting by 30 also
     * compensates for the factor of one-half applied in MATLAB.
     */
    int32_t output = sat_q31(accumulator >> 30);

    filter->x2 = filter->x1;
    filter->x1 = input;
    filter->y2 = filter->y1;
    filter->y1 = output;

    return output;
}

int main(void)
{
    /* Create one state object for each generated biquad section. */
    biQuadFilter_t filters[8];

    for (int section = 0; section < 8; section++)
    {
        int32_t coefficients[5] = {
            biquads_q31[section][0], /* b0 / 2 */
            biquads_q31[section][1], /* b1 / 2 */
            biquads_q31[section][2], /* b2 / 2 */
            biquads_q31[section][4], /* a1 / 2 */
            biquads_q31[section][5]  /* a2 / 2 */
        };

        biQuadFilter_Init(&filters[section], coefficients);
    }

    /* Initialize the input step-test array. */
    filter_init(X, Y);

    /* Process every input sample through all eight cascaded biquads. */
    for (int i = 0; i < 250; i++)
    {
        /* Convert the Q1.15 input sample to Q1.31. */
        int32_t stage_value = (int32_t)X[i] * 65536;

        for (int section = 0; section < 8; section++)
        {
            stage_value =
                biQuadFilter_Process(&filters[section], stage_value);
        }

        /* Convert the final Q1.31 result back to Q1.15. */
        Y[i] = (int16_t)(stage_value >> 16);

        printf("Y[%2d] = %+6hi = %04hX ....... X[%2d] = %8.5f\n",
               i, Y[i], (unsigned int)(uint16_t)Y[i],
               i, ((float)X[i]) / 32768.0f);
    }

    return 0;
}
