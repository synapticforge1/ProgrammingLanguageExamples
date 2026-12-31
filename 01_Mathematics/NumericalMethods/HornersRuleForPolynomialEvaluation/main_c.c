// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

double horner(double *coeffs, int s, double x)
{
  int i;
  double res = 0.0;

  for(i=s-1; i >= 0; i--)
  {
    res = res * x + coeffs[i];
  }
  return res;
}


int main(void)
{
  double coeffs[] = { -19.0, 7.0, -4.0, 6.0 };

  printf("%.0f\n", horner(coeffs, sizeof(coeffs)/sizeof(double), 3.0));
  return 0;
}
