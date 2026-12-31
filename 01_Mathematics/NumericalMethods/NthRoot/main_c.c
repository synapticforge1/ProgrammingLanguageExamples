// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
#include <stdio.h>
#include <float.h>

double pow_ (double x, int e) {
    int i;
    double r = 1;
    for (i = 0; i < e; i++) {
        r *= x;
    }
    return r;
}

double root (int n, double x) {
    double d, r = 1;
    if (!x) {
        return 0;
    }
    if (n < 1 || (x < 0 && !(n&1))) {
        return 0.0 / 0.0; /* NaN */
    }
    do {
        d = (x / pow_(r, n - 1) - r) / n;
        r += d;
    }
    while (d >= DBL_EPSILON * 10 || d <= -DBL_EPSILON * 10);
    return r;
}

void root_name (int n, char *buf, size_t size) {
    if (n == 1) snprintf(buf, size, "identity");
    else if (n == 2) snprintf(buf, size, "square root");
    else if (n == 3) snprintf(buf, size, "cube root");
    else snprintf(buf, size, "%dth root", n);
}

int main () {
    int inputs[3][3] = {{10, 5, 34}, {20, 10, 42}, {30, 2, 5}}; /* precision, n, x */
    char name[32], desc[80];
    printf("Nth Root:\n");
    for (int i = 0; i < 50; i++) putchar('-');
    putchar('\n');
    for (int i = 0; i < 3; i++) {
        int precision = inputs[i][0], n = inputs[i][1], x = inputs[i][2];
        root_name(n, name, sizeof name);
        snprintf(desc, sizeof desc, "%s of %d at precision %d", name, x, precision);
        printf("%-40s -> %.*f\n", desc, precision, root(n, x));
    }
    return 0;
}
