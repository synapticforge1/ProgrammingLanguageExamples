// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the 3x3 Wikipedia matrix; the reflection sign follows the task text (a = sign(x_k) * ||x||,
// as main_py.py), so Q and R carry the same signs as the other languages; the polynomial fit (task 2) is added;
// values print rounded to 6 decimals in Python repr form (D74).
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>

typedef struct {
	int m, n;
	double ** v;
} mat_t, *mat;

mat matrix_new(int m, int n)
{
	mat x = malloc(sizeof(mat_t));
	x->v = malloc(sizeof(double*) * m);
	x->v[0] = calloc(sizeof(double), m * n);
	for (int i = 0; i < m; i++)
		x->v[i] = x->v[0] + n * i;
	x->m = m;
	x->n = n;
	return x;
}

void matrix_delete(mat m)
{
	free(m->v[0]);
	free(m->v);
	free(m);
}

void matrix_transpose(mat m)
{
	for (int i = 0; i < m->m; i++) {
		for (int j = 0; j < i; j++) {
			double t = m->v[i][j];
			m->v[i][j] = m->v[j][i];
			m->v[j][i] = t;
		}
	}
}

mat matrix_copy(int n, double a[][n], int m)
{
	mat x = matrix_new(m, n);
	for (int i = 0; i < m; i++)
		for (int j = 0; j < n; j++)
			x->v[i][j] = a[i][j];
	return x;
}

mat matrix_mul(mat x, mat y)
{
	if (x->n != y->m) return 0;
	mat r = matrix_new(x->m, y->n);
	for (int i = 0; i < x->m; i++)
		for (int j = 0; j < y->n; j++)
			for (int k = 0; k < x->n; k++)
				r->v[i][j] += x->v[i][k] * y->v[k][j];
	return r;
}

mat matrix_minor(mat x, int d)
{
	mat m = matrix_new(x->m, x->n);
	for (int i = 0; i < d; i++)
		m->v[i][i] = 1;
	for (int i = d; i < x->m; i++)
		for (int j = d; j < x->n; j++)
			m->v[i][j] = x->v[i][j];
	return m;
}

/* c = a + b * s */
double *vmadd(double a[], double b[], double s, double c[], int n)
{
	for (int i = 0; i < n; i++)
		c[i] = a[i] + s * b[i];
	return c;
}

/* m = I - v v^T */
mat vmul(double v[], int n)
{
	mat x = matrix_new(n, n);
	for (int i = 0; i < n; i++)
		for (int j = 0; j < n; j++)
			x->v[i][j] = -2 *  v[i] * v[j];
	for (int i = 0; i < n; i++)
		x->v[i][i] += 1;

	return x;
}

/* ||x|| */
double vnorm(double x[], int n)
{
	double sum = 0;
	for (int i = 0; i < n; i++) sum += x[i] * x[i];
	return sqrt(sum);
}

/* y = x / d */
double* vdiv(double x[], double d, double y[], int n)
{
	for (int i = 0; i < n; i++) y[i] = x[i] / d;
	return y;
}

/* take c-th column of m, put in v */
double* mcol(mat m, double *v, int c)
{
	for (int i = 0; i < m->m; i++)
		v[i] = m->v[i][c];
	return v;
}

/* print like Python repr of round(x, 6), -0.0 as 0.0 */
void fmt_num(double x, char *buf)
{
	sprintf(buf, "%.6f", x);
	int n = (int)strlen(buf);
	while (n > 0 && buf[n - 1] == '0' && buf[n - 2] != '.') buf[--n] = 0;
	if (strcmp(buf, "-0.0") == 0) strcpy(buf, "0.0");
}

void matrix_show(mat m)
{
	char buf[64];
	for(int i = 0; i < m->m; i++) {
		putchar('[');
		for (int j = 0; j < m->n; j++) {
			fmt_num(m->v[i][j], buf);
			printf(j ? " %s" : "%s", buf);
		}
		puts("]");
	}
}

void householder(mat m, mat *R, mat *Q)
{
	mat q[m->m];
	mat z = m, z1;
	for (int k = 0; k < m->n && k < m->m - 1; k++) {
		double e[m->m], x[m->m], a;
		z1 = matrix_minor(z, k);
		if (z != m) matrix_delete(z);
		z = z1;

		mcol(z, x, k);
		a = vnorm(x, m->m);
		if (x[k] < 0) a = -a;

		for (int i = 0; i < m->m; i++)
			e[i] = (i == k) ? 1 : 0;

		vmadd(x, e, a, e, m->m);
		vdiv(e, vnorm(e, m->m), e, m->m);
		q[k] = vmul(e, m->m);
		z1 = matrix_mul(q[k], z);
		if (z != m) matrix_delete(z);
		z = z1;
	}
	matrix_delete(z);
	*Q = q[0];
	*R = matrix_mul(q[0], m);
	for (int i = 1; i < m->n && i < m->m - 1; i++) {
		z1 = matrix_mul(q[i], *Q);
		if (i > 1) matrix_delete(*Q);
		*Q = z1;
		matrix_delete(q[i]);
	}
	matrix_delete(q[0]);
	z = matrix_mul(*Q, m);
	matrix_delete(*R);
	*R = z;
	matrix_transpose(*Q);
}

double in[][3] = {
	{ 12, -51,   4},
	{  6, 167, -68},
	{ -4,  24, -41},
};

/* task 2: least squares by QR, solved by back substitution */
mat polyfit(double xs[], double ys[], int m, int n)
{
	mat a = matrix_new(m, n + 1), b = matrix_new(m, 1), R, Q;
	for (int i = 0; i < m; i++) {
		for (int j = 0; j <= n; j++)
			a->v[i][j] = pow(xs[i], j);
		b->v[i][0] = ys[i];
	}
	householder(a, &R, &Q);
	matrix_transpose(Q);
	mat qtb = matrix_mul(Q, b);
	mat x = matrix_new(n + 1, 1);
	for (int k = n; k >= 0; k--) {
		double sum = 0;
		for (int j = k + 1; j <= n; j++)
			sum += R->v[k][j] * x->v[j][0];
		x->v[k][0] = (qtb->v[k][0] - sum) / R->v[k][k];
	}
	matrix_delete(a); matrix_delete(b); matrix_delete(R); matrix_delete(Q); matrix_delete(qtb);
	return x;
}

int main()
{
	mat R, Q;
	mat x = matrix_copy(3, in, 3);
	householder(x, &R, &Q);

	puts("q:"); matrix_show(Q);
	puts("r:"); matrix_show(R);

	double xs[] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
	double ys[] = {1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321};
	mat p = polyfit(xs, ys, 11, 2);
	char buf[64];
	puts("\npolyfit:");
	putchar('[');
	for (int j = 0; j < p->m; j++) {
		fmt_num(p->v[j][0], buf);
		printf(j ? " %s" : "%s", buf);
	}
	puts("]");

	matrix_delete(x);
	matrix_delete(R);
	matrix_delete(Q);
	matrix_delete(p);
	return 0;
}
