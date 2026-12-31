// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output format (phi and the error printed with snprintf %.14g, 14 significant digits, D74). See ATTRIBUTION.md.
#include <iostream>
#include <cmath>
#include <cstdio>
#include <string>

using namespace std;

// %.14g: exact rounding, an exact tie going to the even digit
string fmt(double x) {
    char buf[64];
    snprintf(buf, sizeof buf, "%.14g", x);
    return buf;
}

int main() {
    double oldPhi = 1.0, phi = 1.0, limit = 1e-5;
    int iters = 0;
    while (true) {
        phi = 1.0 + 1.0 / oldPhi;
        iters++;
        if (abs(phi - oldPhi) <= limit) break;
        oldPhi = phi;
    }
    cout << "Final value of phi : " << fmt(phi) << endl;
    double actualPhi = (1.0 + sqrt(5.0)) / 2.0;
    cout << "Number of iterations : "<< iters << endl;
    cout << "Error (approx) : " << fmt(phi - actualPhi) << endl;
    return 0;
}
