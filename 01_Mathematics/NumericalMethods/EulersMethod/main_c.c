// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the one table that main_py.py prints (step 10, one line per step); the steps 2 and 5 and the analytic solution are left out.
#include <stdio.h>

typedef double (*deriv_f)(double, double);
#define FMT "%6.3f %6.3f\n"

void ivp_euler(deriv_f f, double y, int step, int end_t)
{
    int t = 0;

    do {
        printf(FMT, (double)t, y);
        y += step * f(t, y);
    } while ((t += step) <= end_t);
}

double cooling(double t, double temp)
{
    (void)t;
    return -0.07 * (temp - 20);
}

int main(void)
{
    ivp_euler(cooling, 100, 10, 100);

    return 0;
}
