// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output format (the list of main_py.py, n = 1 to 5, each value rounded to 14 significant digits with snprintf %.14g, D74). See ATTRIBUTION.md.
#include <complex>
#include <cmath>
#include <cstdio>
#include <iostream>
#include <string>

double const pi = 4 * std::atan(1);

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

int main()
{
  for (int n = 1; n <= 5; ++n)
  {
    std::cout << "[";
    for (int k = 0; k < n; ++k)
    {
      std::complex<double> z = std::polar(1.0, 2*pi*k/n);
      double r = z.real(), i = z.imag();
      if (std::abs(r) < 1e-6) r = 0;
      if (std::abs(i) < 1e-6) i = 0;
      if (k) std::cout << ", ";
      if (k == 0) std::cout << "1";
      else if (i == 0) std::cout << fmt(r);
      else if (r == 0) std::cout << fmt(i) << "i";
      else std::cout << fmt(r) << " + " << fmt(i) << "i";
    }
    std::cout << "]" << std::endl;
  }
}
