// Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
// Transliterated from main_go.go (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The matrices print like main_py.py (whole numbers after rounding).
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

typedef struct {
    int rows, cols;
    double *v;
} Matrix;

static Matrix mat_new(int rows, int cols) {
    Matrix m = {rows, cols, calloc((size_t)rows * cols, sizeof(double))};
    return m;
}

static void mat_free(Matrix m) { free(m.v); }

#define AT(m, i, j) ((m).v[(i) * (m).cols + (j)])

static Matrix mat_from(int n, const double *vals) {
    Matrix m = mat_new(n, n);
    for (int i = 0; i < n * n; i++) m.v[i] = vals[i];
    return m;
}

static Matrix add(Matrix a, Matrix b) {
    Matrix c = mat_new(a.rows, a.cols);
    for (int i = 0; i < a.rows; i++)
        for (int j = 0; j < a.cols; j++) AT(c, i, j) = AT(a, i, j) + AT(b, i, j);
    return c;
}

static Matrix sub(Matrix a, Matrix b) {
    Matrix c = mat_new(a.rows, a.cols);
    for (int i = 0; i < a.rows; i++)
        for (int j = 0; j < a.cols; j++) AT(c, i, j) = AT(a, i, j) - AT(b, i, j);
    return c;
}

static Matrix mul(Matrix a, Matrix b) {
    Matrix c = mat_new(a.rows, b.cols);
    for (int i = 0; i < a.rows; i++)
        for (int j = 0; j < b.cols; j++)
            for (int k = 0; k < b.rows; k++) AT(c, i, j) += AT(a, i, k) * AT(b, k, j);
    return c;
}

// Quarter q (0..3: top-left, top-right, bottom-left, bottom-right) of a square matrix.
static Matrix quarter(Matrix m, int q) {
    int h = m.rows / 2;
    int r0 = (q / 2) * h, c0 = (q % 2) * h;
    Matrix out = mat_new(h, h);
    for (int i = 0; i < h; i++)
        for (int j = 0; j < h; j++) AT(out, i, j) = AT(m, r0 + i, c0 + j);
    return out;
}

static Matrix from_quarters(Matrix q[4]) {
    int h = q[0].rows;
    Matrix m = mat_new(2 * h, 2 * h);
    for (int k = 0; k < 4; k++) {
        int r0 = (k / 2) * h, c0 = (k % 2) * h;
        for (int i = 0; i < h; i++)
            for (int j = 0; j < h; j++) AT(m, r0 + i, c0 + j) = AT(q[k], i, j);
    }
    return m;
}

static Matrix strassen(Matrix a, Matrix b) {
    if (a.rows != a.cols || b.rows != b.cols || a.rows != b.rows) {
        fprintf(stderr, "Matrices must be square and of equal size.\n");
        exit(1);
    }
    if (a.rows == 0 || (a.rows & (a.rows - 1)) != 0) {
        fprintf(stderr, "Size of matrices must be a power of two.\n");
        exit(1);
    }
    if (a.rows == 1) return mul(a, b);

    Matrix qa[4], qb[4];
    for (int k = 0; k < 4; k++) {
        qa[k] = quarter(a, k);
        qb[k] = quarter(b, k);
    }
    Matrix t[16];
    t[0] = sub(qa[1], qa[3]);  t[1] = add(qb[2], qb[3]);
    t[2] = add(qa[0], qa[3]);  t[3] = add(qb[0], qb[3]);
    t[4] = sub(qa[0], qa[2]);  t[5] = add(qb[0], qb[1]);
    t[6] = add(qa[0], qa[1]);
    t[7] = sub(qb[1], qb[3]);
    t[8] = sub(qb[2], qb[0]);
    t[9] = add(qa[2], qa[3]);
    Matrix p1 = strassen(t[0], t[1]);
    Matrix p2 = strassen(t[2], t[3]);
    Matrix p3 = strassen(t[4], t[5]);
    Matrix p4 = strassen(t[6], qb[3]);
    Matrix p5 = strassen(qa[0], t[7]);
    Matrix p6 = strassen(qa[3], t[8]);
    Matrix p7 = strassen(t[9], qb[0]);

    Matrix q[4];
    Matrix x = add(p1, p2), y = sub(x, p4);
    q[0] = add(y, p6);
    q[1] = add(p4, p5);
    q[2] = add(p6, p7);
    Matrix u = sub(p2, p3), v = add(u, p5);
    q[3] = sub(v, p7);
    Matrix result = from_quarters(q);

    for (int k = 0; k < 4; k++) { mat_free(qa[k]); mat_free(qb[k]); mat_free(q[k]); }
    for (int k = 0; k < 10; k++) mat_free(t[k]);
    mat_free(p1); mat_free(p2); mat_free(p3); mat_free(p4); mat_free(p5); mat_free(p6); mat_free(p7);
    mat_free(x); mat_free(y); mat_free(u); mat_free(v);
    return result;
}

// Prints like Python: [[19, 22], [43, 50]]; every value is rounded to a whole number.
static void print_matrix(const char *label, Matrix m) {
    printf("%s[", label);
    for (int i = 0; i < m.rows; i++) {
        printf("%s[", i ? ", " : "");
        for (int j = 0; j < m.cols; j++) {
            long long r = llround(AT(m, i, j));
            printf("%s%lld", j ? ", " : "", r);
        }
        printf("]");
    }
    printf("]\n");
}

int main(void) {
    const double av[] = {1, 2, 3, 4};
    const double bv[] = {5, 6, 7, 8};
    const double cv[] = {1, 1, 1, 1, 2, 4, 8, 16, 3, 9, 27, 81, 4, 16, 64, 256};
    const double dv[] = {4, -3, 4.0 / 3, -1.0 / 4,
                         -13.0 / 3, 19.0 / 4, -7.0 / 3, 11.0 / 24,
                         3.0 / 2, -2, 7.0 / 6, -1.0 / 4,
                         -1.0 / 6, 1.0 / 4, -1.0 / 6, 1.0 / 24};
    const double ev[] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16};
    const double fv[] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
    Matrix a = mat_from(2, av), b = mat_from(2, bv), c = mat_from(4, cv);
    Matrix d = mat_from(4, dv), e = mat_from(4, ev), f = mat_from(4, fv);

    printf("Naive matrix multiplication:\n");
    Matrix r;
    r = mul(a, b); print_matrix("  a * b = ", r); mat_free(r);
    r = mul(c, d); print_matrix("  c * d = ", r); mat_free(r);
    r = mul(e, f); print_matrix("  e * f = ", r); mat_free(r);

    printf("Strassen's matrix multiplication:\n");
    r = strassen(a, b); print_matrix("  a * b = ", r); mat_free(r);
    r = strassen(c, d); print_matrix("  c * d = ", r); mat_free(r);
    r = strassen(e, f); print_matrix("  e * f = ", r); mat_free(r);

    mat_free(a); mat_free(b); mat_free(c); mat_free(d); mat_free(e); mat_free(f);
    return 0;
}
