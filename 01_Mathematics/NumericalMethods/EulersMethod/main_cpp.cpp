// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the one table that main_py.py prints (step 10, one line per step); the steps 2 and 5 and the analytic solution are left out. The end time b is included.
#include <iomanip>
#include <iostream>

typedef double F(double, double);

/*
Approximates y(t) in y'(t)=f(t,y) with y(a)=y0 and
t=a..b and the step size h.
*/
void euler(F f, double y0, double a, double b, double h)
{
    double y = y0;
    for (double t = a; t <= b; t += h)
    {
        std::cout << std::fixed << std::setprecision(3) << std::setw(6) << t << " " << std::setw(6) << y << "\n";
        y += h * f(t, y);
    }
}

// Example: Newton's cooling law
double newtonCoolingLaw(double, double t)
{
    return -0.07 * (t - 20);
}

int main()
{
    euler(newtonCoolingLaw, 100, 0, 100, 10);
}
