// Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  var text = 'Hello,How,Are,You,Today';
  var tokens = text.split(',');
  print(tokens.join('.'));
}
