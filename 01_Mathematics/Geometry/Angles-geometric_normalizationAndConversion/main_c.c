// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py's table: normalization keeps the sign, as the task says, each value rounded to 4 decimals). See ATTRIBUTION.md.
#include <stdio.h>
#include <math.h>
#include <string.h>

#define PI 3.141592653589793
#define TWO_PI 6.283185307179586

static double normalize(double a, double n) {
  while (a <= -n) a += n;
  while (a >= n) a -= n;
  return a;
}
double normalize2deg(double a) {return normalize(a, 360);}
double normalize2grad(double a) {return normalize(a, 400);}
double normalize2mil(double a) {return normalize(a, 6400);}
double normalize2rad(double a) {return normalize(a, TWO_PI);}

double deg2grad(double a) {return a * 10 / 9;}
double deg2mil(double a) {return a * 160 / 9;}
double deg2rad(double a) {return a * PI / 180;}

double grad2deg(double a) {return a * 9 / 10;}
double grad2mil(double a) {return a * 16;}
double grad2rad(double a) {return a * PI / 200;}

double mil2deg(double a) {return a * 9 / 160;}
double mil2grad(double a) {return a / 16;}
double mil2rad(double a) {return a * PI / 3200;}

double rad2deg(double a) {return a * 180 / PI;}
double rad2grad(double a) {return a * 200 / PI;}
double rad2mil(double a) {return a * 3200 / PI;}

double same(double a) {return a;}

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed), so a value such as 0.05625, which is
// not exactly a tie, is rounded the way Python does.
static void fmt(double x, char *out) {
  double a = fabs(x), p = a * 10000.0;
  double c = 134217729.0 * a, ah = c - (c - a), al = a - ah;
  double e = (ah * 10000.0 - p) + al * 10000.0;
  double r = floor(p), t = (p - r) - 0.5;
  long long n = (long long)r;
  if (t > 0 || (t == 0 && e > 0)) n++;
  else if (t == 0 && e == 0 && (n & 1)) n++;
  char frac[8];
  snprintf(frac, sizeof frac, "%04lld", n % 10000);
  int len = 4;
  while (len > 1 && frac[len - 1] == '0') len--;
  frac[len] = 0;
  sprintf(out, "%s%lld.%s", x < 0 ? "-" : "", n / 10000, frac);
}

static void cell(double x, int last) {
  char b[64];
  fmt(x, b);
  if (last) printf("%s\n", b); else printf("%-16s", b);
}

int main(void) {
  double angles[12] = {-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000};
  const char *names[4] = {"Degrees", "Gradians", "Mils", "Radians"};
  double (*normal[4])(double) = {normalize2deg, normalize2grad, normalize2mil, normalize2rad};
  double (*convert[4][4])(double) = {
    {same, deg2grad, deg2mil, deg2rad},
    {grad2deg, same, grad2mil, grad2rad},
    {mil2deg, mil2grad, same, mil2rad},
    {rad2deg, rad2grad, rad2mil, same}};
  printf("%-16s%-16s%-16s%-16s%-16s%-16s%s\n", "Angle", "Normalized", "Unit", "Degrees", "Gradians", "Mils", "Radians");
  for (int k = 0; k < 12; k++) {
    for (int i = 0; i < 4; i++) {
      double n = normal[i](angles[k]);
      cell(angles[k], 0);
      cell(n, 0);
      printf("%-16s", names[i]);
      for (int j = 0; j < 4; j++) cell(convert[i][j](n), j == 3);
    }
  }
  return 0;
}
