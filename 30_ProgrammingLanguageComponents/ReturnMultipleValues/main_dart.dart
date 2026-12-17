// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(int, int) addsub(int x, int y) => (x + y, x - y);

void main() {
  final (sum, difference) = addsub(33, 12);
  print('33 + 12 = $sum');
  print('33 - 12 = $difference');
}
