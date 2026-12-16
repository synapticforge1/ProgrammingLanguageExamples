// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no Dart solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
class Evaluator {
  final String s;
  final int a, b;
  int pos = 0;
  Evaluator(this.s, this.a, this.b);

  int peek() {
    while (pos < s.length && s[pos] == ' ') {
      pos++;
    }
    return pos < s.length ? s.codeUnitAt(pos) : 0;
  }

  bool isDigit(int c) => c >= 48 && c <= 57;
  bool isAlpha(int c) => c >= 97 && c <= 122;

  int unary() {
    final c = peek();
    if (c == 45) {
      pos++;
      return -unary();
    }
    if (isDigit(c)) {
      var n = 0;
      while (pos < s.length && isDigit(s.codeUnitAt(pos))) {
        n = n * 10 + (s.codeUnitAt(pos) - 48);
        pos++;
      }
      return n;
    }
    if (isAlpha(c)) {
      final start = pos;
      while (pos < s.length && isAlpha(s.codeUnitAt(pos))) {
        pos++;
      }
      final name = s.substring(start, pos);
      if (name == 'abs') {
        if (peek() != 40) throw FormatException('expected (');
        pos++;
        final v = expr();
        if (peek() != 41) throw FormatException('expected )');
        pos++;
        return v < 0 ? -v : v;
      }
      if (name == 'a') return a;
      if (name == 'b') return b;
      throw FormatException('unknown name $name');
    }
    throw FormatException('unexpected character');
  }

  int expr() {
    var v = unary();
    while (peek() == 42) {
      pos++;
      v *= unary();
    }
    return v;
  }

  int run() {
    final v = expr();
    if (peek() != 0) throw FormatException('trailing input');
    return v;
  }
}

void main() {
  int a = -5, b = 7;
  print(Evaluator('abs(a * b)', a, b).run());
}
