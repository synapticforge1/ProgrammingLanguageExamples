// Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
// Transliterated from main_rs.rs (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const char SEPARATOR = '|';
const char ESCAPE = '^';
const string STRING = "one^|uno||three^^^^|four^^^|^cuatro|";

string[] tokenize(string s) {
  string[] tokens = {};
  var token = new StringBuilder();
  int i = 0;
  while (i < s.length) {
    char ch = s[i];
    i++;
    if (ch == SEPARATOR) {
      tokens += token.str;
      token = new StringBuilder();
    } else if (ch == ESCAPE) {
      if (i < s.length) {
        token.append_c(s[i]);
        i++;
      }
    } else {
      token.append_c(ch);
    }
  }
  tokens += token.str;
  return tokens;
}

void main() {
  string[] tokens = tokenize(STRING);
  var sb = new StringBuilder("[");
  for (int i = 0; i < tokens.length; i++) {
    if (i > 0) sb.append(", ");
    sb.append("'" + tokens[i] + "'");
  }
  sb.append("]");
  print("%s\n", sb.str);
}
