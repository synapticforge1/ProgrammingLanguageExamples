// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output format (the double version only; phi and the error printed with %.14g, 14 significant digits, D74). See ATTRIBUTION.md.
#include <stdio.h>
#include <math.h>

static void
using_double ()                 /* C2x does not require "void". */
{
  int count = 0;
  double phi0 = 1.0;
  double phi1;
  double difference;
  do
    {
      phi1 = 1.0 + (1.0 / phi0);
      difference = fabs (phi1 - phi0);
      phi0 = phi1;
      count += 1;
    }
  while (1.0e-5 < difference);

  printf ("Final value of phi : %.14g\n", phi1);
  printf ("Number of iterations : %d\n", count);
  printf ("Error (approx) : %.14g\n",
          phi1 - (0.5 * (1.0 + sqrt (5.0))));
}

int
main ()                         /* C2x does not require "void". */
{
  using_double ();
}
