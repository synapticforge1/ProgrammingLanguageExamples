// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Transliterated from main_py.py (Rosetta Code has no Dart solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
  final String op; // 'n' for a number leaf
  final double value;
  final Node? left, right;
  Node(this.op, this.value, this.left, this.right);

  double eval() {
    if (op == 'n') return value;
    final a = left!.eval(), b = right!.eval();
    switch (op) {
      case '+': return a + b;
      case '-': return a - b;
      case '*': return a * b;
      default: return a / b;
    }
  }
}

// precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
int stackPrec(String op) => op == '(' ? 0 : (op == '+' || op == '-') ? 2 : 3;
// precedence an arriving operator reduces against (index 2 of main_py's tuple)
int arrivePrec(String op) => op == '(' ? 8 : (op == '+' || op == '-') ? 2 : 3;

class Yaccer {
  final List<String> operstak = [];
  final List<Node> nodestak = [];
  bool expectValue = true; // state1 (a value or open paren) versus state2 (an operator or close paren)

  void v(String valStrg) {
    if (!expectValue) { syntaxErr(valStrg); return; }
    nodestak.add(Node('n', double.parse(valStrg), null, null));
    expectValue = false;
  }

  void o(String operchar) {
    if (expectValue) { syntaxErr(operchar); return; }
    redeuce(arrivePrec(operchar));
    operstak.add(operchar);
    expectValue = true;
  }

  void po(String operchar) {
    if (!expectValue) { syntaxErr(operchar); return; }
    redeuce(arrivePrec(operchar));
    operstak.add(operchar);
    expectValue = true;
  }

  void syntaxErr(String char) {
    print('parse error - near operator "$char"');
  }

  void pc(String operchar) {
    if (expectValue) { syntaxErr(operchar); return; }
    redeuce(1);
    if (operstak.isNotEmpty) {
      operstak.removeLast(); // pop off open parenthesis
    } else {
      print('Error - no open parenthesis matches close parens.');
    }
    expectValue = false;
  }

  Node end() {
    redeuce(0);
    return nodestak.removeLast();
  }

  void redeuce(int precidence) {
    while (operstak.isNotEmpty) {
      if (stackPrec(operstak.last) < precidence) break;
      final oper = operstak.removeLast();
      final vrgt = nodestak.removeLast();
      final vlft = nodestak.removeLast();
      nodestak.add(Node(oper, 0, vlft, vrgt));
    }
  }
}

Node lex(String exprssn, Yaccer p) {
  int? bgn;
  int cp = -1;
  for (final c in exprssn.split('')) {
    cp += 1;
    if ('+-/*()'.contains(c)) {
      if (bgn != null) {
        p.v(exprssn.substring(bgn, cp));
        bgn = null;
      }
      if (c == '(') {
        p.po(c);
      } else if (c == ')') {
        p.pc(c);
      } else {
        p.o(c);
      }
    } else if (' \t'.contains(c)) {
      if (bgn != null) {
        p.v(exprssn.substring(bgn, cp));
        bgn = null;
      }
    } else if ('0123456789'.contains(c)) {
      bgn ??= cp;
    } else {
      print('Invalid character in expression');
      if (bgn != null) {
        p.v(exprssn.substring(bgn, cp));
        bgn = null;
      }
    }
  }
  if (bgn != null) {
    p.v(exprssn.substring(bgn, cp + 1));
    bgn = null;
  }
  return p.end();
}

String fmt(double x) => x == x.floorToDouble() ? x.toInt().toString() : x.toString();

void main() {
  const expr = '(1+3)*7';
  final astTree = lex(expr, Yaccer());
  print('$expr = ${fmt(astTree.eval())}');
}
