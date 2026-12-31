// Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (the header and main are one file; operator* and operator/ fixed to the task's formula; shared output format). See ATTRIBUTION.md.
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <print>
#include <string>

// %.14g (exact rounding, ties to even), plus ".0" on a whole number (Python's repr); D74: the last digits of the full values depend on the math library
std::string fmt(double x)
{
  char buf[64];
  std::snprintf(buf, sizeof buf, "%.14g", x);
  std::string s = buf;
  if (s.find('.') == std::string::npos && s.find('e') == std::string::npos)
    s += ".0";
  return s;
}

class Approx {
public:
    Approx(double _v, double _s = 0.0) : v(_v), s(_s) {}

    operator std::string() const {
        return std::format("I(value={}, delta={})", fmt(v), fmt(s));
    }

    Approx operator +(const Approx& a) const { return Approx(v + a.v, sqrt(s * s + a.s * a.s)); }
    Approx operator +(double d) const { return Approx(v + d, s); }
    Approx operator -(const Approx& a) const { return Approx(v - a.v, sqrt(s * s + a.s * a.s)); }
    Approx operator -(double d) const { return Approx(v - d, s); }

    Approx operator *(const Approx& a) const {
        const double t = v * a.v;
        return Approx(t, sqrt(t * t * (s * s / (v * v) + a.s * a.s / (a.v * a.v))));
    }

    Approx operator *(double d) const { return Approx(v * d, fabs(d * s)); }

    Approx operator /(const Approx& a) const {
        const double t = v / a.v;
        return Approx(t, sqrt(t * t * (s * s / (v * v) + a.s * a.s / (a.v * a.v))));
    }

    Approx operator /(double d) const { return Approx(v / d, fabs(s / d)); }

    Approx pow(double d) const {
        const double t = ::pow(v, d);
        return Approx(t, fabs(t * d * s / v));
    }

private:
    double v, s;
};

int main(const int argc, const char* argv[]) {
    const Approx x1(100, 1.1);
    const Approx x2(200, 2.2);
    const Approx y1(50, 1.2);
    const Approx y2(100, 2.3);
    std::println("Distance between points");
    std::println("  p1: ({}, {})", std::string(x1), std::string(y1));
    std::println("  and p2: ({}, {})", std::string(x2), std::string(y2));
    std::println("  = {}", std::string(((x1 - x2).pow(2.) + (y1 - y2).pow(2.)).pow(0.5)));

    return EXIT_SUCCESS;
}
