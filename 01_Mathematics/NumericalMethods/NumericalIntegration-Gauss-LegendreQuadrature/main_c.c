// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The rule runs for 3 to 9 nodes (N is a variable). The page's loop test fdim(x, x1) > 2e-16 is fabs(x - x1) > 1e-14 here: fdim is 0 as soon as
// x goes down, which left some roots after one step (20.0311 instead of 20.0356 for 5 nodes). The listing of the roots and weights is left out.
#include <stdio.h>
#include <math.h>

#define MAXN 9
int N;
double Pi;
double lroots[MAXN];
double weight[MAXN];
double lcoef[MAXN + 1][MAXN + 1] = {{0}};

void lege_coef(void)
{
	int n, i;
	lcoef[0][0] = lcoef[1][1] = 1;
	for (n = 2; n <= N; n++) {
		lcoef[n][0] = -(n - 1) * lcoef[n - 2][0] / n;
		for (i = 1; i <= n; i++)
			lcoef[n][i] = ((2 * n - 1) * lcoef[n - 1][i - 1]
					 - (n - 1) * lcoef[n - 2][i] ) / n;
	}
}

double lege_eval(int n, double x)
{
	int i;
	double s = lcoef[n][n];
	for (i = n; i; i--)
		s = s * x + lcoef[n][i - 1];
	return s;
}

double lege_diff(int n, double x)
{
	return n * (x * lege_eval(n, x) - lege_eval(n - 1, x)) / (x * x - 1);
}

void lege_roots(void)
{
	int i;
	double x, x1;
	for (i = 1; i <= N; i++) {
		x = cos(Pi * (i - .25) / (N + .5));
		// Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
		do {
			x1 = x;
			x -= lege_eval(N, x) / lege_diff(N, x);
		} while (fabs(x - x1) > 1e-14);
		lroots[i - 1] = x;

		x1 = lege_diff(N, x);
		weight[i - 1] = 2 / ((1 - x * x) * x1 * x1);
	}
}

double lege_inte(double (*f)(double), double a, double b)
{
	double c1 = (b - a) / 2, c2 = (b + a) / 2, sum = 0;
	int i;
	for (i = 0; i < N; i++)
		sum += weight[i] * f(c1 * lroots[i] + c2);
	return c1 * sum;
}

int main(void)
{
	Pi = atan2(1, 1) * 4;

	for (N = 3; N <= MAXN; N++) {
		lege_coef();
		lege_roots();
		printf("%d   %.10g\n", N, lege_inte(exp, -3, 3));
	}
	return 0;
}
