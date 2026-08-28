// FIR_float_baseline.c
//
// Floating-point reference version of the filter. The fixed-point versions are
// checked against this one.
//
// Unlike the others, this version reads the coefficients from a text file at
// run time rather than holding them in an array. It must therefore be run from
// the directory that contains FIR_coefficients.txt, or it prints "Not able to
// open the file" and produces zeros.

// Build:
//   gcc -Wall -Wextra -O2 FIR_float_baseline.c -o FIR_float_baseline -lm
//
// Run (from this directory, so the coefficient file is found):
//   ./FIR_float_baseline

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>


#define COEFF_LEN 63
#define INPUT_LEN 128
#define NEG_FLT_MAX 0xFF7FFFF
#define FS 500000.0f



int read_coefficients( float *coefficients);
void filter_init ( float *X , float *Y);

int main(){

    printf("FIR floating point program starting...\r\n");

    float X[INPUT_LEN];
    float Y[INPUT_LEN];
    float h[COEFF_LEN]; 
    memset(X,0,sizeof(X));
    filter_init(X,Y);
    if(read_coefficients(h) == 0){
        printf("successfully read coefficients from text file\r\n");
    }

    int n=0;
    float sum=0;
    for(int n = 0; n < INPUT_LEN; n++){
        
        for(int k = 0; k < COEFF_LEN; k++ ){
            sum += h[k]*X[n-k]; 
        }

        Y[n] = sum;
        sum=0;
        printf("%f\r\n",Y[n]);
    }
    


    return 0;
}

void filter_init ( float *X , float *Y) {
    float f_pass = 62500.0f;    // in band, should pass
    float f_stop = 150000.0f;   // out of band, should be rejected
    for (int n = 0; n < INPUT_LEN; n++) {
        X[n] = sinf(2.0f * M_PI * f_pass / FS * n)
             + sinf(2.0f * M_PI * f_stop / FS * n);
    }
}


int read_coefficients(float *coefficients){

    FILE *fptr;
    fptr = fopen("FIR_coefficients.txt","r");
    char myString[100];
    char *endptr;
    int i =0;
    if(fptr != NULL) {
        // Read the content and print it
        while(fgets(myString, 100, fptr)) {
            coefficients[i++] = strtof(myString,&endptr);
        }
    }
    else{
        printf("Not able to open the file.");
        return 1;
    }

    fclose(fptr);
    return 0;
}