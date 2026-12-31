// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (the Rosetta Code C solution uses a different elimination, whose last digits differ, so every language follows main_py.py). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Each value prints rounded to 14 significant digits with %.14g (D74); the unused permutation sign d is left out.
#include <math.h>
#include <stdio.h>
#include <string.h>

// no fused multiply-add: the last digits of this ill-conditioned system change with it, and the other languages never fuse
#pragma STDC FP_CONTRACT OFF

#define N 6

// %.14g (D74), plus ".0" on a whole number (Python's repr)
static void fmt(double x, char *buf) {
    sprintf(buf, "%.14g", x);
    if (!strchr(buf, '.') && !strchr(buf, 'e'))
        strcat(buf, ".0");
}

// Lower Upper Decomposition (in place); returns 0 for a singular matrix
static int ludcmp(double A[N][N], int idx[N]) {
    double vv[N];
    for (int i = 0; i < N; i++) {
        double max = 0;
        for (int j = 0; j < N; j++) {
            double temp = fabs(A[i][j]);
            if (temp > max) max = temp;
        }
        if (max == 0) return 0; // Singular Matrix!
        vv[i] = 1 / max; // Scaling
    }
    double tiny = 1e-20; // in case pivot element is zero
    for (int i = 0;; i++) {
        for (int j = 0; j < i; j++) {
            double sum = A[j][i];
            for (int k = 0; k < j; k++) sum -= A[j][k] * A[k][i];
            A[j][i] = sum;
        }
        int jmax = 0;
        double max = 0;
        for (int j = i; j < N; j++) {
            double sum = A[j][i];
            for (int k = 0; k < i; k++) sum -= A[j][k] * A[k][i];
            A[j][i] = sum;
            double temp = vv[j] * fabs(sum);
            if (temp >= max) {
                max = temp;
                jmax = j;
            }
        }
        if (i <= jmax) {
            for (int j = 0; j < N; j++) {
                double temp = A[jmax][j];
                A[jmax][j] = A[i][j];
                A[i][j] = temp;
            }
            vv[jmax] = vv[i];
        }
        idx[i] = jmax;
        if (i == N - 1) break;
        double temp = A[i][i];
        if (temp == 0) A[i][i] = temp = tiny;
        temp = 1 / temp;
        for (int j = i + 1; j < N; j++) A[j][i] *= temp;
    }
    return 1;
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
static void lubksb(double A[N][N], const int idx[N], double b[N]) {
    int ii = -1;
    for (int i = 0; i < N; i++) {
        int ix = idx[i];
        double sum = b[ix];
        b[ix] = b[i];
        if (ii > -1)
            for (int j = ii; j < i; j++) sum -= A[i][j] * b[j];
        else if (sum != 0)
            ii = i;
        b[i] = sum;
    }
    for (int i = N - 1; i >= 0; i--) {
        double sum = b[i];
        for (int j = i + 1; j < N; j++) sum -= A[i][j] * b[j];
        b[i] = sum / A[i][i];
    }
}

int main(void) {
    double A[N][N] = {
        {1.00, 0.00, 0.00,  0.00,  0.00,   0.00},
        {1.00, 0.63, 0.39,  0.25,  0.16,   0.10},
        {1.00, 1.26, 1.58,  1.98,  2.49,   3.13},
        {1.00, 1.88, 3.55,  6.70, 12.62,  23.80},
        {1.00, 2.51, 6.32, 15.88, 39.90, 100.28},
        {1.00, 3.14, 9.87, 31.01, 97.41, 306.02}
    };
    double b[N] = {-0.01, 0.61, 0.91, 0.99, 0.60, 0.02};
    int idx[N];
    if (!ludcmp(A, idx)) return 0;
    lubksb(A, idx, b);
    char buf[64];
    printf("[");
    for (int i = 0; i < N; i++) {
        fmt(b[i], buf);
        printf("%s%s", i ? ", " : "", buf);
    }
    printf("]\n");
    return 0;
}
