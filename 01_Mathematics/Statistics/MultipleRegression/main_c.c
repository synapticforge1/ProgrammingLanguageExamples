// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The GSL library is replaced by the small matrix and vector types below. multifit_linear works as gsl_multifit_linear does:
// scale the columns, take the singular value decomposition of X, solve. The SVD is the one-sided Jacobi method, which GSL
// offers as gsl_linalg_SV_decomp_jacobi. The covariance and chi-squared, which the RC code never prints, are left out.
// The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

double w[] = {	52.21, 53.12, 54.48, 55.84, 57.20,
		58.57, 59.93, 61.29, 63.11, 64.47,
		66.28, 68.10, 69.92, 72.19, 74.46 };
double h[] = {	1.47, 1.50, 1.52, 1.55, 1.57,
		1.60, 1.63, 1.65, 1.68, 1.70,
		1.73, 1.75, 1.78, 1.80, 1.83	};

typedef struct { int size1, size2; double *data; } matrix;
typedef struct { int size; double *data; } vector;

static double *alloc_doubles(int n)
{
	double *p = calloc(n, sizeof(double));
	if (!p) { fprintf(stderr, "out of memory\n"); exit(1); }
	return p;
}

static matrix matrix_calloc(int n1, int n2) { return (matrix){ n1, n2, alloc_doubles(n1 * n2) }; }
static vector vector_calloc(int n) { return (vector){ n, alloc_doubles(n) }; }
static double *at(matrix *m, int i, int j) { return &m->data[i * m->size2 + j]; }

/* rotate columns p and q of m */
static void rotate(matrix *m, int p, int q, double c, double s)
{
	for (int i = 0; i < m->size1; i++) {
		double a = *at(m, i, p), b = *at(m, i, q);
		*at(m, i, p) = c * a - s * b;
		*at(m, i, q) = s * a + c * b;
	}
}

/* one-sided Jacobi: A = U S V'; the columns of A become U S */
static void sv_decomp_jacobi(matrix *A, matrix *V)
{
	int n = A->size2;
	for (int j = 0; j < n; j++) *at(V, j, j) = 1;

	for (int sweep = 0, rotated = 1; rotated && sweep < 50; sweep++) {
		rotated = 0;
		for (int p = 0; p < n - 1; p++)
			for (int q = p + 1; q < n; q++) {
				double pp = 0, qq = 0, pq = 0;
				for (int i = 0; i < A->size1; i++) {
					double a = *at(A, i, p), b = *at(A, i, q);
					pp += a * a;
					qq += b * b;
					pq += a * b;
				}
				if (fabs(pq) <= 1e-15 * sqrt(pp * qq)) continue;
				rotated = 1;
				double zeta = (qq - pp) / (2 * pq);
				double t = copysign(1, zeta) / (fabs(zeta) + sqrt(1 + zeta * zeta));
				double c = 1 / sqrt(1 + t * t);
				rotate(A, p, q, c, c * t);
				rotate(V, p, q, c, c * t);
			}
	}
}

/* least squares fit of y = X beta */
static void multifit_linear(matrix *X, vector *y, vector *beta)
{
	int n = X->size1, k = X->size2;
	matrix A = matrix_calloc(n, k), V = matrix_calloc(k, k);
	vector D = vector_calloc(k);

	/* balance the columns */
	for (int j = 0; j < k; j++) {
		for (int i = 0; i < n; i++) D.data[j] += fabs(*at(X, i, j));
		if (D.data[j] == 0) D.data[j] = 1;
		for (int i = 0; i < n; i++) *at(&A, i, j) = *at(X, i, j) / D.data[j];
	}

	sv_decomp_jacobi(&A, &V);

	/* beta = V S^-1 U' y, then undo the scaling */
	for (int s = 0; s < k; s++) {
		double ss = 0, uy = 0;
		for (int i = 0; i < n; i++) {
			ss += *at(&A, i, s) * *at(&A, i, s);
			uy += *at(&A, i, s) * y->data[i];
		}
		if (ss == 0) continue;
		for (int j = 0; j < k; j++) beta->data[j] += *at(&V, j, s) * (uy / ss);
	}
	for (int j = 0; j < k; j++) beta->data[j] /= D.data[j];

	free(A.data);
	free(V.data);
	free(D.data);
}

int main(void)
{
	int n = sizeof(h)/sizeof(double);
	matrix X = matrix_calloc(n, 3);
	vector Y = vector_calloc(n);
	vector beta = vector_calloc(3);

	for (int i = 0; i < n; i++) {
		Y.data[i] = w[i];

		*at(&X, i, 0) = 1;
		*at(&X, i, 1) = h[i];
		*at(&X, i, 2) = h[i] * h[i];
	}

	multifit_linear(&X, &Y, &beta);

	printf("[");
	for (int i = 0; i < 3; i++)
		printf(i ? " %.4f" : "%.4f", beta.data[i]);
	printf("]\n");

	free(X.data);
	free(Y.data);
	free(beta.data);
	return 0;
}
