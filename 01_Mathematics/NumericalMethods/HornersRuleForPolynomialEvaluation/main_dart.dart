// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
num horner(List<num> coeffs, num x) {
  num acc = 0;
  for (final c in coeffs.reversed) {
    acc = acc * x + c;
  }
  return acc;
}

void main() {
  print(horner([-19, 7, -4, 6], 3));
}
