// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String stripChars(String s, String r) {
  return s.split('').where((c) => !r.contains(c)).join('');
}

void main() {
  print(stripChars("She was a soul stripper. She took my heart!", 'aei'));
}
