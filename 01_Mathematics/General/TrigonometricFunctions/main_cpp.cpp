// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Each value is printed through snprintf "%.14g" (D74): 14 significant digits, an exact tie to the even digit.
#include <iostream>
#include <cmath>
#include <cstdio>
#include <string>

#ifdef M_PI // defined by all POSIX systems and some non-POSIX ones
double const pi = M_PI;
#else
double const pi = 4*std::atan(1);
#endif

double const degree = pi/180;

std::string g14(double x)
{
  char b[64];
  std::snprintf(b, sizeof b, "%.14g", x);
  return b;
}

int main()
{
  double const rad = pi/4;
  double const deg = 45.0;
  std::cout << "Sine: " << g14(std::sin(rad)) << " " << g14(std::sin(deg*degree)) << "\n";
  std::cout << "Cosine: " << g14(std::cos(rad)) << " " << g14(std::cos(deg*degree)) << "\n";
  std::cout << "Tangent: " << g14(std::tan(rad)) << " " << g14(std::tan(deg*degree)) << "\n";

  double const arcsine = std::asin(std::sin(rad));
  std::cout << "Arcsine: " << g14(arcsine) << " " << g14(arcsine/degree) << "\n";
  double const arccosine = std::acos(std::cos(rad));
  std::cout << "Arccosine: " << g14(arccosine) << " " << g14(arccosine/degree) << "\n";
  double const arctangent = std::atan(std::tan(rad));
  std::cout << "Arctangent: " << g14(arctangent) << " " << g14(arctangent/degree) << "\n";

  return 0;
}
