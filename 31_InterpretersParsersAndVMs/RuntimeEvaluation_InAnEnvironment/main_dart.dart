// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
class Parser {
  final String s;
  final Map<String, int> env;
  int pos = 0;

  Parser(this.s, this.env);

  int run() {
    var v = parsePower();
    skip();
    if (pos != s.length) throw FormatException('trailing input');
    return v;
  }

  void skip() {
    while (pos < s.length && s[pos] == ' ') {
      pos++;
    }
  }

  bool isDigit(int c) => c >= 48 && c <= 57;
  bool isAlpha(int c) => (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 95;

  int parseAtom() {
    skip();
    if (pos < s.length && isDigit(s.codeUnitAt(pos))) {
      var v = 0;
      while (pos < s.length && isDigit(s.codeUnitAt(pos))) {
        v = v * 10 + (s.codeUnitAt(pos++) - 48);
      }
      return v;
    }
    if (pos < s.length && isAlpha(s.codeUnitAt(pos))) {
      var start = pos;
      while (pos < s.length && (isAlpha(s.codeUnitAt(pos)) || isDigit(s.codeUnitAt(pos)))) {
        pos++;
      }
      var value = env[s.substring(start, pos)];
      if (value == null) throw FormatException('unbound name');
      return value;
    }
    if (pos < s.length && s[pos] == '(') {
      pos++;
      var v = parsePower();
      skip();
      if (pos >= s.length || s[pos] != ')') throw FormatException('expected )');
      pos++;
      return v;
    }
    throw FormatException('syntax error');
  }

  // power := atom [ "**" power ]   (right associative)
  int parsePower() {
    var base = parseAtom();
    skip();
    if (s.startsWith('**', pos)) {
      pos += 2;
      var e = parsePower();
      var r = 1;
      for (var i = 0; i < e; i++) {
        r *= base;
      }
      return r;
    }
    return base;
  }
}

int evalIn(String code, Map<String, int> env) => Parser(code, env).run();

int evalWithX(String code, int a, int b) => evalIn(code, {'x': b}) - evalIn(code, {'x': a});

void main() {
  print(evalWithX('2 ** x', 3, 5));
}
