// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

// Keeps a * b + c as two roundings on every processor, so the results are the same everywhere.
#pragma STDC FP_CONTRACT OFF

#define END 10.0
#define VALUES 1000

typedef double (*Slope)(double t, double y);

static double slope(double t, double y) { return t * sqrt(y); }

// The textbook form: works for any slope function and keeps every point.
static double general(Slope f, int steps) {
    double h = END / steps;
    double *ys = malloc((steps + 1) * sizeof *ys);
    if (!ys) exit(1);
    ys[0] = 1;
    for (int i = 0; i < steps; i++) {
        double t = i * h, y = ys[i];
        double k1 = h * f(t, y);
        double k2 = h * f(t + h / 2, y + k1 / 2);
        double k3 = h * f(t + h / 2, y + k2 / 2);
        double k4 = h * f(t + h, y + k3);
        ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6;
    }
    double last = ys[steps];
    free(ys);
    return last;
}

// The same method with the slope written into the loop, and only the last point kept.
static double written_out(double y, int steps) {
    double h = END / steps, half = h / 2, sixth = h / 6;
    for (int i = 0; i < steps; i++) {
        double t = i * h, mid = t + half;
        double a = t * sqrt(y);
        double b = mid * sqrt(y + half * a);
        double c = mid * sqrt(y + half * b);
        double d = (t + h) * sqrt(y + h * c);
        y += sixth * (a + 2 * (b + c) + d);
    }
    return y;
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
static double extrapolation(Slope f, int steps) {
    double h = END / steps, y = 1, table[7];
    for (int i = 0; i < steps; i++) {
        double t = i * h, first = f(t, y);
        for (int k = 0; k < 7; k++) {
            int parts = 2 * (k + 1);
            double part = h / parts;
            double before = y, now = y + part * first;
            for (int s = 1; s < parts; s++) {
                double next = before + 2 * part * f(t + s * part, now);
                before = now;
                now = next;
            }
            table[k] = (before + now + part * f(t + h, now)) / 2;
            for (int j = k - 1; j >= 0; j--) {
                double ratio = (double)parts / (2 * (j + 1));
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1);
            }
        }
        y = table[0];
    }
    return y;
}

// Finishes one start value before it begins the next.
static void one_by_one(double *ys, int steps) {
    for (int i = 0; i < VALUES; i++) ys[i] = written_out(ys[i], steps);
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so the compiler
// turns the inner loop into vector instructions.
static void side_by_side(double *ys, int steps) {
    double h = END / steps, half = h / 2, sixth = h / 6;
    for (int step = 0; step < steps; step++) {
        double t = step * h, mid = t + half, end = t + h;
        for (int i = 0; i < VALUES; i++) {
            double y = ys[i];
            double a = t * sqrt(y);
            double b = mid * sqrt(y + half * a);
            double c = mid * sqrt(y + half * b);
            double d = end * sqrt(y + h * c);
            ys[i] = y + sixth * (a + 2 * (b + c) + d);
        }
    }
}

static double run_general(int steps) { return general(slope, steps); }
static double run_written_out(int steps) { return written_out(1, steps); }
static double run_extrapolation(int steps) { return extrapolation(slope, steps); }

static void report_one(const char *name, int steps, double (*solve)(int)) {
    clock_t start = clock();
    double y = solve(steps);
    double ms = (double)(clock() - start) * 1000.0 / CLOCKS_PER_SEC;
    // Neighbouring doubles near 676 are 2^-43 apart, so this is a whole number.
    int units = (int)((y - 676) * 0x1p43);
    printf("One start value, %s, %d steps: y(10) = %.6f, off by %d units in the last place\n", name, steps, y, units);
    fprintf(stderr, "One start value, %s, %d steps: %.3f ms\n", name, steps, ms);
}

static void report_many(const char *name, int steps, void (*solve)(double *, int)) {
    static double ys[VALUES];
    for (int i = 0; i < VALUES; i++) ys[i] = 1 + i / 100.0;
    clock_t start = clock();
    solve(ys, steps);
    double ms = (double)(clock() - start) * 1000.0 / CLOCKS_PER_SEC;
    double total = 0;
    for (int i = 0; i < VALUES; i++) total += ys[i];
    printf("%d start values, %s, %d steps: sum of y(10) = %.6f\n", VALUES, name, steps, total);
    fprintf(stderr, "%d start values, %s, %d steps: %.3f ms\n", VALUES, name, steps, ms);
}

int main(void) {
    report_one("general", 1000000, run_general);
    report_one("written out", 1000000, run_written_out);
    report_one("extrapolation", 10, run_extrapolation);
    report_many("one by one", 1000, one_by_one);
    report_many("side by side", 1000, side_by_side);
    return 0;
}
