// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  for (final s in ['http%3A%2F%2Ffoo%20bar%2F', 'google.com/search?q=%60Abdu%27l-Bah%C3%A1', '%25%32%35']) {
    print(Uri.decodeComponent(s));
  }
}
