// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output format (the output of main_py.py, each value rounded to 14 significant digits with snprintf %.14g, D74); the solution's vec.hpp is not on the page, so a small vec struct with the same operators stands in for it. See ATTRIBUTION.md.
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>

struct vec {
    double x, y;

    // the vector of the given slope and length, as main_py.py builds it
    static vec from_slope(double slope, double length) {
        double angle = std::atan(slope);
        return { length * std::sin(angle), length * std::cos(angle) };
    }

    vec operator+(vec b) const { return { x + b.x, y + b.y }; }
    vec operator-(vec b) const { return { x - b.x, y - b.y }; }
    vec operator*(double s) const { return { x * s, y * s }; }
    vec operator/(double s) const { return { x / s, y / s }; }
};

// %.14g (exact rounding, ties to even), plus ".0" on a whole number (Python's repr)
std::string fmt(double x)
{
    char buf[64];
    std::snprintf(buf, sizeof buf, "%.14g", x);
    std::string s = buf;
    if (s.find('.') == std::string::npos && s.find('e') == std::string::npos)
        s += ".0";
    return s;
}

inline void println(vec a)
{
    std::cout << "Vector(slope=" << fmt(a.y / a.x) << ", length=" << fmt(std::sqrt(a.x * a.x + a.y * a.y)) << ")\n";
}

int main()
{
    vec v1 = vec::from_slope(1, 1);

    std::cout << "Pretty print:\n";
    println(v1);

    std::cout << "\nAddition:\n";
    vec v2 = v1 + v1;
    println(v2);

    std::cout << "\nSubtraction:\n";
    println(v2 - v1);

    std::cout << "\nMultiplication:\n";
    println(v1 * 2);

    std::cout << "\nDivision:\n";
    println(v2 / 2);

    return EXIT_SUCCESS;
}
