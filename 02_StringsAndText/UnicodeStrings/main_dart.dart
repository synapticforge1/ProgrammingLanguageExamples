// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  var u = 'abcdé';
  // runes yields code points (u.codeUnits would give UTF-16 units)
  print(u.runes.last);
}
