// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data (the four matrices of main_py.py) and its output format: results are printed with %.1f, as Python prints these whole floats. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

double det_in(double **in, int n, int perm)
{
	if (n == 1) return in[0][0];

	double sum = 0, *m[--n];
	for (int i = 0; i < n; i++)
		m[i] = in[i + 1] + 1;

	for (int i = 0, sgn = 1; i <= n; i++) {
		sum += sgn * (in[i][0] * det_in(m, n, perm));
		if (i == n) break;

		m[i] = in[i] + 1;
		if (!perm) sgn = -sgn;
	}
	return sum;
}

/* wrapper function */
double det(double *in, int n, int perm)
{
	double *m[n];
	for (int i = 0; i < n; i++)
		m[i] = in + (n * i);

	return det_in(m, n, perm);
}

int main(void)
{
	double m1[] = { 1 };
	double m2[] = { 1, 2,
			3, 4 };
	double m3[] = {	2, 9, 4,
			7, 5, 3,
			6, 1, 8 };
	double m4[] = {	1, 2, 3, 4,
			4, 5, 6, 7,
			7, 8, 9, 10,
			10, 11, 12, 13 };
	double *ms[] = { m1, m2, m3, m4 };

	for (int n = 1; n <= 4; n++) {
		printf("m%d -> \n", n);
		printf("  determinant = %.1f\n", det(ms[n - 1], n, 0));
		printf("  permanent   = %.1f\n\n", det(ms[n - 1], n, 1));
	}

	return 0;
}
