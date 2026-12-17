// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared variable list. See ATTRIBUTION.md.
// The RC code (int_least32_t, the unions) is kept; the sizes of the shared variables are printed too.
#include <stdio.h>
#include <complex.h>
#include <stdint.h>

int_least32_t foo;

union u {
  int i;
  long l;
  double d;
  /* ... */
};

union must_be_at_least_512_bytes {
  int interesting_datum;
  char padding[512];
};

int main(void) {
    int i = 5;
    char r = '5';
    double f = 5.;
    double _Complex c = 5.0 * I;
    printf("i: %zu bytes\n", sizeof(i));
    printf("r: %zu bytes\n", sizeof(r));
    printf("f: %zu bytes\n", sizeof(f));
    printf("c: %zu bytes\n", sizeof(c));

    int_least8_t iMin = 5;
    unsigned char rMin = '5';
    float fMin = 5.;
    float _Complex cMin = 5.0f * I;
    printf("iMin: %zu bytes\n", sizeof(iMin));
    printf("rMin: %zu bytes\n", sizeof(rMin));
    printf("fMin: %zu bytes\n", sizeof(fMin));
    printf("cMin: %zu bytes\n", sizeof(cMin));

    printf("foo (int_least32_t): %zu bytes\n", sizeof(foo));
    printf("union u: %zu bytes\n", sizeof(union u));
    printf("union must_be_at_least_512_bytes: %zu bytes\n", sizeof(union must_be_at_least_512_bytes));
    return 0;
}
