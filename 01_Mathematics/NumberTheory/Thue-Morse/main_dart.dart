// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  var m = '0';
  print(m);
  for (var i = 0; i < 6; i++) {
    final flipped = m.split('').map((c) => c == '0' ? '1' : '0').join();
    m = m + flipped;
    print(m);
  }
}
