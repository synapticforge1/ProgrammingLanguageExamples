// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for a build without the GNU Scientific Library. See ATTRIBUTION.md.
// gsl_multifit_linear solves the least-squares problem with a singular value decomposition; svd_solve does the same here,
// with one-sided Jacobi rotations.
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

/* Least squares by SVD: X (obs rows, p columns, row by row) is rotated until its columns are orthogonal,
   X * V = U * S, and then c = V * S^-1 * U^T * y. X is overwritten. */
static void svd_solve(int obs, int p, double *X, const double *y, double *c)
{
  double *V = calloc((size_t)(p * p), sizeof(double));
  for (int j = 0; j < p; j++) V[j*p + j] = 1.0;

  bool rotated = true;
  for (int sweep = 0; rotated && sweep < 50; sweep++) {
    rotated = false;
    for (int j = 0; j < p - 1; j++) {
      for (int k = j + 1; k < p; k++) {
        double jj = 0.0, kk = 0.0, jk = 0.0;
        for (int i = 0; i < obs; i++) {
          jj += X[i*p + j] * X[i*p + j];
          kk += X[i*p + k] * X[i*p + k];
          jk += X[i*p + j] * X[i*p + k];
        }
        if (fabs(jk) <= 1e-15 * sqrt(jj * kk)) continue;
        rotated = true;
        double zeta = (kk - jj) / (2.0 * jk);
        double t = (zeta >= 0.0 ? 1.0 : -1.0) / (fabs(zeta) + sqrt(1.0 + zeta * zeta));
        double cs = 1.0 / sqrt(1.0 + t * t), sn = cs * t;
        for (int i = 0; i < obs; i++) {
          double a = X[i*p + j], b = X[i*p + k];
          X[i*p + j] = cs * a - sn * b;
          X[i*p + k] = sn * a + cs * b;
        }
        for (int i = 0; i < p; i++) {
          double a = V[i*p + j], b = V[i*p + k];
          V[i*p + j] = cs * a - sn * b;
          V[i*p + k] = sn * a + cs * b;
        }
      }
    }
  }

  for (int i = 0; i < p; i++) c[i] = 0.0;
  for (int j = 0; j < p; j++) {
    double ss = 0.0, uy = 0.0; /* the squared singular value, and the column times y */
    for (int i = 0; i < obs; i++) {
      ss += X[i*p + j] * X[i*p + j];
      uy += X[i*p + j] * y[i];
    }
    for (int i = 0; i < p; i++) c[i] += V[i*p + j] * uy / ss;
  }
  free(V);
}

bool polynomialfit(int obs, int degree,
         double *dx, double *dy, double *store) /* n, p */
{
  double *X = malloc((size_t)(obs * degree) * sizeof(double));
  if (!X) return false;

  for (int i = 0; i < obs; i++) {
    for (int j = 0; j < degree; j++) {
      X[i*degree + j] = pow(dx[i], j);
    }
  }

  svd_solve(obs, degree, X, dy, store);

  free(X);
  return true; /* we do not "analyse" the result
        to know if the fit is "good" */
}

#define NP 11
double x[] = {0,  1,  2,  3,  4,  5,  6,   7,   8,   9,   10};
double y[] = {1,  6,  17, 34, 57, 86, 121, 162, 209, 262, 321};

#define DEGREE 3 /* the number of coefficients */
double coeff[DEGREE];

int main(void)
{
  if (!polynomialfit(NP, DEGREE, x, y, coeff)) return 1;
  printf("Coefficients (High to Low): [%.1f, %.1f, %.1f]\n", coeff[2], coeff[1], coeff[0]);
  printf("Equation: %.1fx^2 + %.1fx + %.1f\n", coeff[2], coeff[1], coeff[0]);
  return 0;
}
