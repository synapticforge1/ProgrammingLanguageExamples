// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <complex.h>
#include <math.h>

/* Main code (the RC test; infinity is also rejected, as main_py.py does) */
static inline int isint(long double complex n)
{
    return cimagl(n) == 0 && isfinite(creall(n)) && nearbyintl(creall(n)) == creall(n);
}

#define CMPPARTS(x, y) ((long double complex)((long double)(x) + \
            I * (long double)(y)))

static void show(double re, double im)
{
    puts(isint(CMPPARTS(re, im)) ? "True" : "False");
}

int main(void)
{
    double re[6] = { 1.0, 2, 3.0, 4.1, 3, 5.6 };
    double im[6] = { 0, 0, 0.0, 0, 4, 0 };
    printf("[");
    for (int i = 0; i < 6; i++)
        printf("%s%s", i ? ", " : "", isint(CMPPARTS(re[i], im[i])) ? "True" : "False");
    printf("]\n");

    show(25.000000, 0);
    show(24.999999, 0);
    show(25.000100, 0);
    show(-2.1e120, 0);
    show(-5e-2, 0);
    show(NAN, 0);
    show(INFINITY, 0);
    show(5.0, 0.0);
    show(5, -5);
    return 0;
}
