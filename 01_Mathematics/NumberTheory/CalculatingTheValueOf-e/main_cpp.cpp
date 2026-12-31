// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output format (the computed e and std::numbers::e, each printed with setprecision(14), D74). See ATTRIBUTION.md.
#include <iostream>
#include <iomanip>
#include <cmath>
#include <numbers>

using namespace std;

int main() {
    const double EPSILON = 1.0e-15;
    unsigned long long fact = 1;
    double e = 2.0, e0;
    int n = 2;
    do {
        e0 = e;
        fact *= n++;
        e += 1.0 / fact;
    }
    while (fabs(e - e0) >= EPSILON);
    cout << setprecision(14);
    cout << "Computed e = " << e << endl;
    cout << "Real e = " << numbers::e << endl;
    return 0;
}
