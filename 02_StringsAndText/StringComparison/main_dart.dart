// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart's String has no < or > operators; compareTo gives the lexical order.
String show(Object v) => v is String ? "'$v'" : '$v';

void compare<T extends Comparable>(T a, T b) {
  final c = a.compareTo(b);
  print('');
  if (c < 0) print('${show(a)} is strictly less than ${show(b)}');
  if (c <= 0) print('${show(a)} is less than or equal to ${show(b)}');
  if (c > 0) print('${show(a)} is strictly greater than ${show(b)}');
  if (c >= 0) print('${show(a)} is greater than or equal to ${show(b)}');
  if (a == b) print('${show(a)} is equal to ${show(b)}');
  if (a != b) print('${show(a)} is not equal to ${show(b)}');
}

void main() {
  compare('YUP', 'YUP');
  compare('BALL', 'BELL');
  compare('24', '123');
  compare(24, 123);
  compare(5, 5);
}
