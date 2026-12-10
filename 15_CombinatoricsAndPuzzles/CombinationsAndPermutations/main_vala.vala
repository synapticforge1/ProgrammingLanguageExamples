// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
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

// The values are positive, so the (int64) cast truncates like floor.
void main() {
    double P = 12.0;
    double C = 60.0;
    double j = 1.0;
    double k = 10.0;
    while (j < P) {
        print("P(%.1f,%.1f) = %s\n", P, j, ((int64) perm(P, j)).to_string());
        j += 1.0;
    }
    while (k < C) {
        print("C(%.1f,%.1f) = %s\n", C, k, ((int64) comb(C, k)).to_string());
        k += 10.0;
    }
}
