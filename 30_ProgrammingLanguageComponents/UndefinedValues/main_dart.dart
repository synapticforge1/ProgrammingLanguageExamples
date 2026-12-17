// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart's sound null safety forbids reading an unassigned or non-nullable variable; Object? holds null for "undefined".
void main() {
  Object? name;
  void check(String which) {
    if (name == null) print('name is undefined at $which check');
  }

  check('first');
  name = 'Chocolate';
  check('second');
  name = null;
  check('third');
  name = 42;
  check('fourth');
  print('Done');
}
