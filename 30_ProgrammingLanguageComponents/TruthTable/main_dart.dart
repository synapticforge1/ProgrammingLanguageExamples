// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no eval for expression strings, so a small recursive-descent evaluator reads the infix text (single-letter variables; & binds tighter than ^, ^ tighter than |; parentheses).
import 'dart:io';

class Evaluator {
  final String text;
  final Map<String, int> env;
  int pos = 0;
  Evaluator(this.text, this.env);

  String peek() {
    while (pos < text.length && text[pos] == ' ') pos++;
    return pos < text.length ? text[pos] : '';
  }

  int parseOr() {
    var v = parseXor();
    while (peek() == '|') { pos++; v = v | parseXor(); }
    return v;
  }

  int parseXor() {
    var v = parseAnd();
    while (peek() == '^') { pos++; v = v ^ parseAnd(); }
    return v;
  }

  int parseAnd() {
    var v = parseAtom();
    while (peek() == '&') { pos++; v = v & parseAtom(); }
    return v;
  }

  int parseAtom() {
    final c = peek();
    pos++;
    if (c == '(') {
      final v = parseOr();
      peek();
      pos++; // the closing parenthesis
      return v;
    }
    return env[c]!;
  }
}

void main() {
  while (true) {
    stdout.write('\nBoolean expression: ');
    final bexp = (stdin.readLineSync() ?? '').trim();
    if (bexp.isEmpty) break;
    final names = <String>[];
    for (final c in bexp.split('')) {
      if (RegExp(r'[A-Za-z]').hasMatch(c) && !names.contains(c)) names.add(c);
    }
    print('\n${names.join(' ')} : $bexp');
    for (var mask = 0; mask < (1 << names.length); mask++) {
      final env = <String, int>{};
      final values = <int>[];
      for (var i = 0; i < names.length; i++) {
        final v = (mask >> (names.length - 1 - i)) & 1;
        env[names[i]] = v;
        values.add(v);
      }
      print('${values.join(' ')} : ${Evaluator(bexp, env).parseOr()}');
    }
  }
  print('\nThank you');
}
