// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints what main_py.py prints: each step of the scan that hits a root or passes one. The secant refinement of the root is left out.
#include <stdio.h>

double f(double x)
{
    return x*x*x-3.0*x*x +2.0*x;
}

int main(void)
{
    double step = 1.0e-3;
    double x = -1.0;
    double value;

    int s = (f(x)> 0.0);

    while (x <= 3.0) {
        value = f(x);
        if (value == 0.0)
            printf("Root found at %e\n", x);
        else if ((value > 0.0) != s)
            printf("Root found near %e\n", x);
        s = (value > 0.0);
        x += step;
    }
    return 0;
}
