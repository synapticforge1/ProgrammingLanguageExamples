// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int horner (int[] coeffs, int x) {
    int acc = 0;
    for (int i = coeffs.length - 1; i >= 0; i--) {
        acc = acc * x + coeffs[i];
    }
    return acc;
}

void main () {
    print ("%d\n", horner ({ -19, 7, -4, 6 }, 3));
}
