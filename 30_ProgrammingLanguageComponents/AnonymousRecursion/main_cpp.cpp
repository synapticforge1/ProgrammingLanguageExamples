// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <cstdio>
#include <optional>

std::optional<double> fib(double n)
{
  if(n < 0)
  {
    return std::nullopt; // the RC code throws; the shared output shows None
  }
  else
  {
    struct actual_fib
    {
        static double calc(double n)
        {
          if(n < 2)
          {
            return n;
          }
          else
          {
            return calc(n-1) + calc(n-2);
          }
        }
    };

    return actual_fib::calc(n);
  }
}

int main()
{
  for (int n : {-1, 0, 1, 2, 3, 4, 5, 10}) {
    auto r = fib(n);
    if (r) std::printf("Fib(%d) = %.0f\n", n, *r);
    else std::printf("Fib(%d) = None\n", n);
  }
  return 0;
}
