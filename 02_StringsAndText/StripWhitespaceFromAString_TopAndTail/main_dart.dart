// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void show(String s) {
  print("'" + s.replaceAll('\t', r'\t').replaceAll('\r', r'\r').replaceAll('\n', r'\n') + "'");
}

void main() {
  const s = ' \t \r \n String with spaces  \t  \r  \n  ';
  show(s);
  // Dart's trimLeft/trimRight/trim remove all Unicode whitespace, including \t \r \n
  show(s.trimLeft());
  show(s.trimRight());
  show(s.trim());
}
