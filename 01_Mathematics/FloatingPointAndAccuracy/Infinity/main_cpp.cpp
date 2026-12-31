// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <limits>
#include <cmath>

double inf()
{
  if (std::numeric_limits<double>::has_infinity)
    return std::numeric_limits<double>::infinity();
  else
    return std::numeric_limits<double>::max();
}

static void show(double x)
{
  std::cout << std::boolalpha;
  std::cout << std::isinf(x) << "\n";
  std::cout << std::isfinite(x) << "\n";
  std::cout << (x < 0) << " " << (x > 0) << "\n";
}

int main()
{
  show(inf());   // +infinity
  show(-inf());  // -infinity
  return 0;
}
