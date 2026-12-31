// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the Rosetta Code version: e = (d - b) / a subtracts two nearly equal numbers (it gives 0 for both roots when
// b = -1e9), so the signs are chosen to add them, and that root is returned first. Numbers print rounded to 14 significant
// digits (D74), because this form of the formula differs from the others in the last digits.
#include <complex.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

typedef double complex cplx;

void quad_root
(double a, double b, double c, cplx * ra, cplx *rb)
{
	double d, e;
	if (!a) {
		*ra = b ? -c / b : 0;
		*rb = 0;
		return;
	}
	if (!c) {
		*ra = 0;
		*rb = -b / a;
		return;
	}

	b /= 2;
	if (fabs(b) > fabs(c)) {
		e = 1 - (a / b) * (c / b);
		d = sqrt(fabs(e)) * fabs(b);
	} else {
		e = (c > 0) ? a : -a;
		e = b * (b / fabs(c)) - e;
		d = sqrt(fabs(e)) * sqrt(fabs(c));
	}

	if (e < 0) {
		e = fabs(d / a);
		d = -b / a;
		*ra = d + I * e;
		*rb = d - I * e;
		return;
	}

	d = (b >= 0) ? d : -d;
	e = -(d + b) / a;       // d and b have the same sign: no cancellation
	d = e ? (c / e) / a : 0;
	*ra = e;
	*rb = d;
	return;
}

// %.14g, plus ".0" on a whole number (Python's repr)
static const char *num(double x, char *buf)
{
	sprintf(buf, "%.14g", x);
	if (!strchr(buf, '.') && !strchr(buf, 'e'))
		strcat(buf, ".0");
	return buf;
}

static void print_root(cplx z)
{
	char re[32], im[32];
	num(creal(z), re);
	num(cimag(z), im);
	if (cimag(z) == 0)
		printf("%s", re);
	else if (creal(z) == 0)
		printf("%si", im);
	else
		printf("%s + %si", re, im);
}

int main()
{
	double equations[][3] = {
		{1.0, 22.0, -1323.0},   // two distinct real roots
		{6.0, -23.0, 20.0},     //   with a != 1.0
		{1.0, -1.0e9, 1.0},     //   with one root near zero
		{1.0, 2.0, 1.0},        // one real root (double root)
		{1.0, 0.0, 1.0},        // two imaginary roots
		{1.0, 1.0, 1.0}         // two complex roots
	};
	char a[32], b[32], c[32];
	for (size_t i = 0; i < sizeof equations / sizeof equations[0]; i++) {
		double *q = equations[i];
		cplx ra, rb;
		quad_root(q[0], q[1], q[2], &ra, &rb);
		printf("Equation(%s, %s, %s)\n", num(q[0], a), num(q[1], b), num(q[2], c));
		if (creal(ra) == creal(rb) && cimag(ra) == cimag(rb)) {
			printf("X1,2 = ");
			print_root(ra);
		} else {
			printf("X1 = ");
			print_root(ra);
			printf(", X2 = ");
			print_root(rb);
		}
		printf("\n");
	}

	return 0;
}
