#include <stdio.h>

double perm(double n, double k) {
    double result = 1.0;
    double i = 0.0;
    while (i < k) {
        result *= n - i;
        i += 1.0;
    }
    return result;
}

double comb(double n, double k) {
    return perm(n, k) / perm(k, k);
}

int main() {
    const double P = 12.0;
    const double C = 60.0;
    double j = 1.0;
    double k = 10.0;
    while (j < P) {
        printf("P(%.0f,%.0f) = %.0f\n", P, j, perm(P, j));
        j += 1.0;
    }
    while (k < C) {
        printf("C(%.0f,%.0f) = %.0f\n", C, k, comb(C, k));
        k += 10.0;
    }
    return 0;
}