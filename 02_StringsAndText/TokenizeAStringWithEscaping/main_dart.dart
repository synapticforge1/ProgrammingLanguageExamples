// Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
// Transliterated from main_rs.rs (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const separator = '|';
const escape = '^';
const string = 'one^|uno||three^^^^|four^^^|^cuatro|';

List<String> tokenize(String s) {
  var token = StringBuffer();
  final tokens = <String>[];
  var i = 0;
  while (i < s.length) {
    final ch = s[i++];
    if (ch == separator) {
      tokens.add(token.toString());
      token = StringBuffer();
    } else if (ch == escape) {
      if (i < s.length) {
        token.write(s[i++]);
      }
    } else {
      token.write(ch);
    }
  }
  tokens.add(token.toString());
  return tokens;
}

void main() {
  print('[${tokenize(string).map((t) => "'$t'").join(', ')}]');
}
