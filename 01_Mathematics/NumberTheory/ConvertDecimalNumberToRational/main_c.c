// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// rat_approx is unchanged; the maximum denominator is 10 million so the exact fractions come out (the page's own
// example output used 1/7 and pi).
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <stdint.h>

/* f : number to convert.
 * num, denom: returned parts of the rational.
 * md: max denominator value.  Note that machine floating point number
 *     has a finite resolution (10e-16 ish for 64 bit double), so specifying
 *     a "best match with minimal error" is often wrong, because one can
 *     always just retrieve the significand and return that divided by 
 *     2**52, which is in a sense accurate, but generally not very useful:
 *     1.0/7.0 would be "2573485501354569/18014398509481984", for example.
 */
void rat_approx(double f, int64_t md, int64_t *num, int64_t *denom)
{
	/*  a: continued fraction coefficients. */
	int64_t a, h[3] = { 0, 1, 0 }, k[3] = { 1, 0, 0 };
	int64_t x, d, n = 1;
	int i, neg = 0;

	if (md <= 1) { *denom = 1; *num = (int64_t) f; return; }

	if (f < 0) { neg = 1; f = -f; }

	while (f != floor(f)) { n <<= 1; f *= 2; }
	d = f;

	/* continued fraction and check denominator each step */
	for (i = 0; i < 64; i++) {
		a = n ? d / n : 0;
		if (i && !a) break;

		x = d; d = n; n = x % n;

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
	*denom = k[1];
	*num = neg ? -h[1] : h[1];
}

static void show(const char *label, double f)
{
	int64_t n, d;
	rat_approx(f, 10000000, &n, &d);
	printf("%s %lld/%lld\n", label, (long long)n, (long long)d);
}

int main()
{
	double floats[3] = { 0.9054054, 0.518518, 0.75 };
	const char *strings[3] = { "0.9054054", "0.518518", "0.75" };
	char label[32];
	int i;

	for (i = 0; i < 3; i++) {
		snprintf(label, sizeof label, "%.7g", floats[i]);
		show(label, floats[i]);
	}
	for (i = 0; i < 3; i++)
		show(strings[i], atof(strings[i]));

	return 0;
}
