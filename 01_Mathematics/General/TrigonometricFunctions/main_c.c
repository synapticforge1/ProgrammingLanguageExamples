/* Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. */
/* Each value is printed with %.14g (D74): 14 significant digits, so the last digits of the math library do not show. */
#include <math.h>
#include <stdio.h>

int main() {
  double pi = 4 * atan(1);
  /*Pi / 4 is 45 degrees. All answers should be the same.*/
  double radians = pi / 4;
  double degrees = 45.0;
  double temp;
  /*sine*/
  printf("Sine: %.14g %.14g\n", sin(radians), sin(degrees * pi / 180));
  /*cosine*/
  printf("Cosine: %.14g %.14g\n", cos(radians), cos(degrees * pi / 180));
  /*tangent*/
  printf("Tangent: %.14g %.14g\n", tan(radians), tan(degrees * pi / 180));
  /*arcsine*/
  temp = asin(sin(radians));
  printf("Arcsine: %.14g %.14g\n", temp, temp * 180 / pi);
  /*arccosine*/
  temp = acos(cos(radians));
  printf("Arccosine: %.14g %.14g\n", temp, temp * 180 / pi);
  /*arctangent*/
  temp = atan(tan(radians));
  printf("Arctangent: %.14g %.14g\n", temp, temp * 180 / pi);

  return 0;
}
