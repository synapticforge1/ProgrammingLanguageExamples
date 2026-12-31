// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (the Rosetta Code C solution needs the GSL library, which verify does not install, so this uses the one-sided Jacobi method of the Rosetta Code V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74). Fused multiply-add is switched off so the last digits match the other languages.
#pragma STDC FP_CONTRACT OFF
#include <stdio.h>
#include <string.h>
#include <math.h>

#define MAXN 4

// %.14g (exact rounding, ties to even), plus ".0" on a whole number (Python's repr)
static void fmt(double x, char *buf)
{
	sprintf(buf, "%.14g", x);
	if (!strchr(buf, '.') && !strchr(buf, 'e'))
		strcat(buf, ".0");
}

static void print_row(const double *r, int n)
{
	char b[64];
	printf("[");
	for (int j = 0; j < n; j++) {
		fmt(r[j], b);
		printf(j ? ", %s" : "%s", b);
	}
	printf("]\n");
}

// a is m x n (row-major, n columns); u is m x n, sigma has n values, vt is n x n; a = u * diag(sigma) * vt
static void svd(int m, int n, const double a[][MAXN], double u[][MAXN], double sigma[], double vt[][MAXN])
{
	double w[MAXN * 2][MAXN], v[MAXN][MAXN];
	for (int i = 0; i < m; i++)
		for (int j = 0; j < n; j++) w[i][j] = a[i][j];
	for (int i = 0; i < n; i++)
		for (int j = 0; j < n; j++) v[i][j] = i == j ? 1.0 : 0.0;
	for (int sweep = 0; sweep < 100; sweep++) {
		double off = 0.0;
		for (int p = 0; p < n - 1; p++) {
			for (int q = p + 1; q < n; q++) {
				double alpha = 0.0, beta = 0.0, gamma = 0.0;
				for (int i = 0; i < m; i++) {
					alpha += w[i][p] * w[i][p];
					beta += w[i][q] * w[i][q];
					gamma += w[i][p] * w[i][q];
				}
				off = fmax(off, fabs(gamma));
				if (alpha == 0.0 || beta == 0.0 || fabs(gamma) <= 1e-14 * sqrt(alpha * beta)) continue;
				double zeta = (beta - alpha) / (2.0 * gamma);
				double t = copysign(1.0 / (fabs(zeta) + sqrt(1.0 + zeta * zeta)), zeta);
				double c = 1.0 / sqrt(1.0 + t * t);
				double s = c * t;
				for (int i = 0; i < m; i++) {
					double wp = w[i][p], wq = w[i][q];
					w[i][p] = c * wp - s * wq;
					w[i][q] = s * wp + c * wq;
				}
				for (int i = 0; i < n; i++) {
					double vp = v[i][p], vq = v[i][q];
					v[i][p] = c * vp - s * vq;
					v[i][q] = s * vp + c * vq;
				}
			}
		}
		if (off < 1e-13) break;
	}
	double sg[MAXN], uu[MAXN * 2][MAXN];
	for (int j = 0; j < n; j++) {
		double norm = 0.0;
		for (int i = 0; i < m; i++) norm += w[i][j] * w[i][j];
		sg[j] = sqrt(norm);
		for (int i = 0; i < m; i++) uu[i][j] = sg[j] > 0.0 ? w[i][j] / sg[j] : 0.0;
	}
	// order of the columns by singular value, descending (insertion sort, stable)
	int order[MAXN];
	for (int j = 0; j < n; j++) {
		int k = j;
		while (k > 0 && sg[order[k - 1]] < sg[j]) { order[k] = order[k - 1]; k--; }
		order[k] = j;
	}
	for (int nj = 0; nj < n; nj++) {
		int oj = order[nj];
		sigma[nj] = sg[oj];
		for (int i = 0; i < m; i++) u[i][nj] = uu[i][oj];
		for (int i = 0; i < n; i++) vt[nj][i] = v[i][oj];
	}
	// sign convention
	for (int j = 0; j < n; j++) {
		double first = 0.0;
		for (int i = 0; i < m; i++)
			if (fabs(u[i][j]) > 1e-9) { first = u[i][j]; break; }
		if (first < 0.0) {
			for (int i = 0; i < m; i++) u[i][j] = -u[i][j];
			for (int i = 0; i < n; i++) vt[j][i] = -vt[j][i];
		}
	}
}

int main(void)
{
	const double data[2][3][MAXN] = {
		{{3, 0}, {4, 5}},
		{{1, 2}, {4, 5}, {5, 3}},
	};
	const int dims[2][2] = {{2, 2}, {3, 2}};
	for (int idx = 0; idx < 2; idx++) {
		int m = dims[idx][0], n = dims[idx][1];
		double a[MAXN][MAXN], u[MAXN][MAXN], vt[MAXN][MAXN], sigma[MAXN];
		for (int i = 0; i < m; i++)
			for (int j = 0; j < n; j++) a[i][j] = data[idx][i][j];
		svd(m, n, a, u, sigma, vt);
		if (idx > 0) printf("\n");
		printf("A (%d x %d):\n", m, n);
		for (int i = 0; i < m; i++) print_row(a[i], n);
		printf("\nU Factor:\n");
		for (int i = 0; i < m; i++) print_row(u[i], n);
		printf("\nSingular Values:\n");
		print_row(sigma, n);
		printf("\nVT Factor:\n");
		for (int i = 0; i < n; i++) print_row(vt[i], n);
		double err = 0.0;
		for (int i = 0; i < m; i++)
			for (int j = 0; j < n; j++) {
				double sum = 0.0;
				for (int k = 0; k < n; k++) sum += u[i][k] * sigma[k] * vt[k][j];
				err = fmax(err, fabs(sum - a[i][j]));
			}
		printf("\nU * Sigma * VT reproduces A: %s\n", err < 1e-12 ? "yes" : "no");
	}
	return 0;
}
