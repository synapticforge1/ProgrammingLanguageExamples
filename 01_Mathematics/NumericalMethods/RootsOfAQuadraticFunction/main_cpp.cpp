// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Numbers print rounded to 14 significant digits (D74): dividing by a first changes the last digits.
#include <cmath>
#include <complex>
#include <cstdio>
#include <iostream>
#include <string>
#include <utility>

typedef std::complex<double> complex;

std::pair<complex, complex>
 solve_quadratic_equation(double a, double b, double c)
{
  b /= a;
  c /= a;
  double discriminant = b*b-4*c;
  if (discriminant < 0)
    return std::make_pair(complex(-b/2, std::sqrt(-discriminant)/2),
                          complex(-b/2, -std::sqrt(-discriminant)/2));

  double root = std::sqrt(discriminant);
  double solution1 = (b > 0)? (-b - root)/2
                            : (-b + root)/2;

  return std::make_pair(solution1, c/solution1);
}

// %.14g, plus ".0" on a whole number (Python's repr)
std::string num(double x)
{
  char buf[32];
  std::snprintf(buf, sizeof buf, "%.14g", x);
  std::string s = buf;
  if (s.find('.') == std::string::npos && s.find('e') == std::string::npos) s += ".0";
  return s;
}

std::string num(const complex& z)
{
  if (z.imag() == 0) return num(z.real());
  if (z.real() == 0) return num(z.imag()) + "i";
  return num(z.real()) + " + " + num(z.imag()) + "i";
}

int main()
{
  const double equations[][3] = {
    {1.0, 22.0, -1323.0},   // two distinct real roots
    {6.0, -23.0, 20.0},     //   with a != 1.0
    {1.0, -1.0e9, 1.0},     //   with one root near zero
    {1.0, 2.0, 1.0},        // one real root (double root)
    {1.0, 0.0, 1.0},        // two imaginary roots
    {1.0, 1.0, 1.0}         // two complex roots
  };
  for (const auto& [a, b, c] : equations)
  {
    std::pair<complex, complex> result = solve_quadratic_equation(a, b, c);
    std::cout << "Equation(" << num(a) << ", " << num(b) << ", " << num(c) << ")\n";
    if (result.first == result.second)
      std::cout << "X1,2 = " << num(result.first) << "\n";
    else
      std::cout << "X1 = " << num(result.first) << ", X2 = " << num(result.second) << "\n";
  }
}
