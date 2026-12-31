/* Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
   Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. */
#include <math.h>	/* HUGE_VAL */
#include <stdio.h>	/* printf() */

double inf(void) {
  return HUGE_VAL;
}

static const char *tf(int x) { return x ? "true" : "false"; }

static void show(double x) {
  printf("%s\n", tf(isinf(x)));
  printf("%s\n", tf(isfinite(x)));
  printf("%s %s\n", tf(x < 0), tf(x > 0));
}

int main() {
  show(inf());   /* +infinity */
  show(-inf());  /* -infinity */
  return 0;
}
