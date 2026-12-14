// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

typedef struct Point
{
  double x;
  double y;
} Point;

int main(void)
{
  Point p = {1.0, 2.5};
  printf("x=%.1f, y=%.1f\n", p.x, p.y);
  return 0;
}
