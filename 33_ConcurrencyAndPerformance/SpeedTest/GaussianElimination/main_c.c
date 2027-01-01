// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define MIN(a, b) ((a) < (b) ? (a) : (b))

// The equations as n rows of n + 1 whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
static void equations(double *a, int n) {
    int64_t seed = 1;
    for (int i = 0; i < n; i++) {
        int64_t total = 0;
        for (int j = 0; j < n; j++) {
            seed = seed * 48271 % 2147483647;
            int64_t number = seed % 2001 - 1000;
            *a++ = (double)number;
            total += number * (j % 10 + 1);
        }
        *a++ = (double)total;
    }
}

// Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
static void pivot(double *a, int n, int k, int from) {
    int w = n + 1, best = k;
    for (int i = k + 1; i < n; i++)
        if (fabs(a[i * w + k]) > fabs(a[best * w + k])) best = i;
    if (best == k) return;
    for (int j = from; j < w; j++) {
        double t = a[k * w + j];
        a[k * w + j] = a[best * w + j];
        a[best * w + j] = t;
    }
}

// row -= factor * top, for the columns from..to-1
static void subtract(double *restrict row, const double *restrict top, double factor, int from, int to) {
    for (int j = from; j < to; j++) row[j] -= factor * top[j];
}

// Finds the answers from the last one to the first.
static void answers(const double *a, int n, double *x) {
    for (int i = n - 1; i >= 0; i--) {
        const double *row = a + i * (n + 1);
        double rest = row[n];
        for (int j = i + 1; j < n; j++) rest -= row[j] * x[j];
        x[i] = rest / row[i];
    }
}

// Clears one column at a time.
static void row_by_row(double *a, int n) {
    int w = n + 1;
    for (int k = 0; k < n; k++) {
        pivot(a, n, k, k);
        const double *top = a + k * w;
        for (int i = k + 1; i < n; i++) subtract(a + i * w, top, a[i * w + k] / top[k], k + 1, w);
    }
}

// row -= the sum of eight factors, each times its own row. The eight rows lie one after another, w numbers apart.
static void subtract_eight(double *restrict row, const double *restrict top, const double *restrict f, int w, int from) {
    for (int j = from; j < w; j++) {
        double number = row[j];
        for (int m = 0; m < 8; m++) number -= f[m] * top[m * w + j];
        row[j] = number;
    }
}

// Clears eight columns at a time.
static void eight_columns(double *a, int n) {
    int w = n + 1;
    for (int first = 0; first < n; first += 8) {
        int last = MIN(first + 8, n);
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for (int k = first; k < last; k++) {
            pivot(a, n, k, first);
            const double *top = a + k * w;
            for (int i = k + 1; i < n; i++) {
                double *row = a + i * w;
                row[k] /= top[k];
                subtract(row, top, row[k], k + 1, last);
            }
        }
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for (int i = first + 1; i < last; i++)
            for (int k = first; k < i; k++) subtract(a + i * w, a + k * w, a[i * w + k], last, w);
        for (int i = last; i < n; i++) {
            double f[8];
            for (int m = 0; m < 8; m++) f[m] = a[i * w + first + m];
            subtract_eight(a + i * w, a + first * w, f, w, last);
        }
    }
}

static void report(const char *name, int n, void (*eliminate)(double *, int)) {
    double *a = malloc((size_t)n * (n + 1) * sizeof *a), *x = malloc(n * sizeof *x);
    if (!a || !x) exit(1);
    equations(a, n);
    clock_t start = clock();
    eliminate(a, n);
    answers(a, n, x);
    double ms = (double)(clock() - start) * 1000.0 / CLOCKS_PER_SEC;
    double total = 0, worst = 0;
    for (int i = 0; i < n; i++) {
        total += x[i];
        worst = fmax(worst, fabs(x[i] - (i % 10 + 1)));
    }
    printf("%s, %d equations: sum of the answers = %.6f, largest error %s 0.000000001\n", name, n, total,
           worst < 1e-9 ? "below" : "NOT below");
    fprintf(stderr, "%s, %d equations: %.3f ms\n", name, n, ms);
    free(a);
    free(x);
}

int main(void) {
    report("Row by row", 500, row_by_row);
    report("Fastest form", 500, eight_columns);
    return 0;
}
