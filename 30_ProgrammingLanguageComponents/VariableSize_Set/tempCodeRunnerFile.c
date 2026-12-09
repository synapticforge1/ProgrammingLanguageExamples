#include <stdio.h>
#include <stdlib.h>
#include <complex.h>
#include <stdint.h>

int main() {
    int i = 5;
    char r = '5';
    double f = 5.;
    double _Complex c = 5.0 * I;
    printf("i: %zu bytes\n", sizeof(i));
    printf("r: %zu bytes\n", sizeof(r));
    printf("f: %zu bytes\n", sizeof(f));
    printf("c: %zu bytes\n", sizeof(c));

    int8_t iMin = 5;
    unsigned char rMin = '5';
    float fMin = 5.;
    float _Complex cMin = 5.0f * I;
    printf("iMin: %zu bytes\n", sizeof(iMin));
    printf("rMin: %zu bytes\n", sizeof(rMin));
    printf("fMin: %zu bytes\n", sizeof(fMin));
    printf("cMin: %zu bytes\n", sizeof(cMin));

    return 0;
}