// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// rat_approx is unchanged except floor: verify's valac line has no -lm, so Math.floor (a libm call) becomes a cast
// to long (f is positive and below 2^63 there). The maximum denominator is 10 million so the exact fractions come out.
struct Fraction {
  public long d;
  public long n;
}

double floor_of (double f) {
  return (double) (long) f;
}

Fraction rat_approx(double f, long md) {
  long a;
  long[] h = {0, 1, 0};
  long[] k = {1, 0, 0};
  long x, d, n = 1;
  bool neg = false;
  if (md <= 1) return {1, (long)f};
  if (f < 0) {
    neg = true;
    f = -f;
  }
  while (f != floor_of(f)) {
    n <<= 1;
    f *= 2;
  }
  d = (long)f;
  for (int i = 0; i < 64; i++) {
    a = (n != 0) ? d / n : 0;
    if (i != 0 && a == 0) break;
    x = d; d = n; n = x %n;
    x = a;
    if (k[1] * a + k[0] >= md) {
      x = (md - k[0]) / k[1];
      if (x * 2 >= a || k[1] >= md)
        i = 65;
      else
        break;
    }
    h[2] = x * h[1] + h[0]; h[0] = h[1]; h[1] = h[2];
    k[2] = x * k[1] + k[0]; k[0] = k[1]; k[1] = k[2];
  }
  return {k[1], neg ? -h[1] : h[1]};
}

void show (string label, double f) {
  var r = rat_approx(f, 10000000);
  print("%s %ld/%ld\n", label, r.n, r.d);
}

void main() {
  double[] floats = {0.9054054, 0.518518, 0.75};
  string[] labels = {"0.9054054", "0.518518", "0.75"};
  for (int i = 0; i < 3; i++) {
    show(labels[i], floats[i]);
  }
  for (int i = 0; i < 3; i++) {
    show(labels[i], double.parse(labels[i]));
  }
}
