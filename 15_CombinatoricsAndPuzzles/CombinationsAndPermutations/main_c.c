// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Transliterated from main_py.py (the Rosetta Code C solution needs GMP, which is not available here). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <math.h>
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

int main(void) {
    const double P = 12.0;
    const double C = 60.0;
    double j = 1.0;
    double k = 10.0;
    while (j < P) {
        printf("P(%.1f,%.1f) = %lld\n", P, j, (long long)floor(perm(P, j)));
        j += 1.0;
    }
    while (k < C) {
        printf("C(%.1f,%.1f) = %lld\n", C, k, (long long)floor(comb(C, k)));
        k += 10.0;
    }
    return 0;
}
