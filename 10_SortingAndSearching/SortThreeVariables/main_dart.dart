// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void demo<T extends Comparable>(T x, T y, T z) {
  print('Before: x = $x; y = $y; z = $z');
  final a = [x, y, z]..sort();
  x = a[0];
  y = a[1];
  z = a[2];
  print('After:  x = $x; y = $y; z = $z');
}

void main() {
  demo<String>('lions, tigers, and', 'bears, oh my!', '(from the "Wizard of OZ")');
  demo<int>(77444, -12, 0);
}
