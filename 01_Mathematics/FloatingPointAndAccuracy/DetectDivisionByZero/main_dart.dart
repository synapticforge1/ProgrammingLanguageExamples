// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Transliterated from main_cs.cs (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String divCheck(int x, int y) {
  try {
    x ~/ y; // integer division throws on a zero divisor
  } catch (e) {
    return 'Attempt to divide by zero';
  }
  return (x / y).toString();
}

void main() {
  print(divCheck(0, 40));
  print(divCheck(40, 0));
}
