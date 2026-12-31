// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py's table: normalization keeps the sign by subtracting a full turn instead of fmod, each value rounded to 4 decimals, no Boost). See ATTRIBUTION.md.
#include <cmath>
#include <cstdio>
#include <functional>
#include <iostream>
#include <string>
#include <vector>

const double PI = 3.141592653589793;

template<typename T>
T normalize(T a, double b) {
    while (a <= -b) a += b;
    while (a >= b) a -= b;
    return a;
}

inline double d2d(double a) { return normalize<double>(a, 360); }
inline double g2g(double a) { return normalize<double>(a, 400); }
inline double m2m(double a) { return normalize<double>(a, 6400); }
inline double r2r(double a) { return normalize<double>(a, 2*PI); }

double d2g(double a) { return g2g(a * 10 / 9); }
double d2m(double a) { return m2m(a * 160 / 9); }
double d2r(double a) { return r2r(a * PI / 180); }
double g2d(double a) { return d2d(a * 9 / 10); }
double g2m(double a) { return m2m(a * 16); }
double g2r(double a) { return r2r(a * PI / 200); }
double m2d(double a) { return d2d(a * 9 / 160); }
double m2g(double a) { return g2g(a / 16); }
double m2r(double a) { return r2r(a * PI / 3200); }
double r2d(double a) { return d2d(a * 180 / PI); }
double r2g(double a) { return g2g(a * 200 / PI); }
double r2m(double a) { return m2m(a * 3200 / PI); }

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
std::string fmt(double x) {
    double a = std::fabs(x), p = a * 10000.0;
    double c = 134217729.0 * a, ah = c - (c - a), al = a - ah;
    double e = (ah * 10000.0 - p) + al * 10000.0;
    double r = std::floor(p), t = (p - r) - 0.5;
    long long n = (long long)r;
    if (t > 0 || (t == 0 && e > 0)) n++;
    else if (t == 0 && e == 0 && (n & 1)) n++;
    std::string frac = std::to_string(10000 + n % 10000).substr(1);
    while (frac.size() > 1 && frac.back() == '0') frac.pop_back();
    return std::string(x < 0 ? "-" : "") + std::to_string(n / 10000) + "." + frac;
}

std::string pad(const std::string &s) { return s + std::string(s.size() < 16 ? 16 - s.size() : 0, ' '); }

int main() {
    std::vector<double> angles = { -2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000 };
    const char *names[4] = { "Degrees", "Gradians", "Mils", "Radians" };
    std::function<double(double)> normal[4] = { d2d, g2g, m2m, r2r };
    std::function<double(double)> convert[4][4] = {
        { [](double a) { return a; }, d2g, d2m, d2r },
        { g2d, [](double a) { return a; }, g2m, g2r },
        { m2d, m2g, [](double a) { return a; }, m2r },
        { r2d, r2g, r2m, [](double a) { return a; } } };
    std::cout << pad("Angle") << pad("Normalized") << pad("Unit") << pad("Degrees") << pad("Gradians") << pad("Mils") << "Radians\n";
    for (double angle : angles) {
        for (int i = 0; i < 4; i++) {
            double n = normal[i](angle);
            std::cout << pad(fmt(angle)) << pad(fmt(n)) << pad(names[i]);
            for (int j = 0; j < 4; j++) std::cout << (j < 3 ? pad(fmt(convert[i][j](n))) : fmt(convert[i][j](n)) + "\n");
        }
    }
    return 0;
}
