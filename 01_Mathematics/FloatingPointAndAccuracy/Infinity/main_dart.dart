// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Transliterated from main_kt.kt (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void show(double x) {
  print(x.isInfinite);
  print(x.isFinite);
  print('${x < 0} ${x > 0}');
}

void main() {
  show(double.infinity); // +∞
  show(double.negativeInfinity); // -∞
}
