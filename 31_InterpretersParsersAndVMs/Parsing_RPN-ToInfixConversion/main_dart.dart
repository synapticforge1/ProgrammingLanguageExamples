// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Entry {
  int prec;
  String expr;
  String rep;
  Entry(this.prec, this.expr, this.rep);
}

const nPrec = 9;

// precedence, right associative
const opa = {
  '^': [4, true],
  '*': [3, false],
  '/': [3, false],
  '+': [2, false],
  '-': [2, false],
};

String parseRPN(String e) {
  final stack = <Entry>[];
  print('TOKEN  STACK');
  for (final tok in e.split(RegExp(r'\s+'))) {
    final op = opa[tok];
    if (op != null) {
      final p = op[0] as int;
      final rAssoc = op[1] as bool;
      final rhs = stack.removeLast();
      final lhs = stack.last;
      if (lhs.prec < p || (lhs.prec == p && rAssoc)) {
        lhs.expr = '(${lhs.expr})';
      }
      lhs.rep = "Node(${rhs.rep},'$tok',${lhs.rep})";
      lhs.expr += ' $tok ';
      if (rhs.prec < p || (rhs.prec == p && !rAssoc)) {
        lhs.expr += '(${rhs.expr})';
      } else {
        lhs.expr += rhs.expr;
      }
      lhs.prec = p;
    } else {
      stack.add(Entry(nPrec, tok, "'$tok'"));
    }
    print('${tok.padRight(7)}[${stack.map((s) => s.rep).join(', ')}]');
  }
  return stack[0].expr;
}

void main() {
  final tests = ['3 4 2 * 1 5 - 2 3 ^ ^ / +', '1 2 + 3 4 + ^ 5 6 + ^'];
  for (var i = 0; i < tests.length; i++) {
    if (i > 0) print('');
    final result = parseRPN(tests[i]);
    print('Input:  ${tests[i]}');
    print('Output: $result');
  }
}
