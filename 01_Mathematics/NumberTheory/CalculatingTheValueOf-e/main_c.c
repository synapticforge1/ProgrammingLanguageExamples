// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output format (the computed e and the math library's e, each rounded to 14 significant digits with %.14g, D74). See ATTRIBUTION.md.
#include <stdio.h>
#include <math.h>

#define EPSILON 1.0e-15

// the C17 mode of this toolchain does not declare M_E
#ifndef M_E
#define M_E 2.7182818284590452354
#endif

int main() {
    unsigned long long fact = 1;
    double e = 2.0, e0;
    int n = 2;
    do {
        e0 = e;
        fact *= n++;
        e += 1.0 / fact;
    }
    while (fabs(e - e0) >= EPSILON);
    printf("Computed e = %.14g\n", e);
    printf("Real e = %.14g\n", M_E);
    return 0;
}
