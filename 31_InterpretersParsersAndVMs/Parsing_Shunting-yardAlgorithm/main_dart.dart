// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
import 'dart:collection';

class ShuntingYard {
  static final Map<String, OperatorInfo> operators = {
    '^': OperatorInfo('^', 4, true),
    '*': OperatorInfo('*', 3, false),
    '/': OperatorInfo('/', 3, false),
    '+': OperatorInfo('+', 2, false),
    '-': OperatorInfo('-', 2, false),
  };

  // the steps: token, action, RPN output, operator stack, notes
  static final List<List<String>> table = [
    ['TOKEN', 'ACTION', 'RPN OUTPUT', 'OP STACK', 'NOTES']
  ];

  static String toPostfix(String infix) {
    List<String> tokens = infix.split(' ');
    Queue<String> stack = Queue<String>();
    List<String> output = [];
    
    void row(String v, String action, String note) {
      table.add([v, action, output.join(' '), stack.join(' '), note]);
    }

    for (String token in tokens) {
      if (isNumeric(token)) {
        output.add(token);
        row(token, 'Add number to output', '');
      } else if (operators.containsKey(token)) {
        String v = token, note = 'Pop ops from stack to output';
        OperatorInfo op1 = operators[token]!;
        while (stack.isNotEmpty && operators.containsKey(stack.last)) {
          OperatorInfo op2 = operators[stack.last]!;
          int c = op1.precedence.compareTo(op2.precedence);
          if (c < 0 || (!op1.rightAssociative && c <= 0)) {
            output.add(stack.removeLast());
            row(v, '(Pop op)', note);
            v = note = '';
          } else {
            break;
          }
        }
        stack.add(token);
        row(v, 'Push op token to stack', '');
      } else if (token == "(") {
        stack.add(token);
        row(token, 'Push op token to stack', '');
      } else if (token == ")") {
        String v = token, note = 'Pop ops from stack to output';
        String top = "";
        while (stack.isNotEmpty && (top = stack.removeLast()) != "(") {
          output.add(top);
          row(v, '(Pop op)', note);
          v = note = '';
        }
        if (top != "(") throw ArgumentError("No matching left parenthesis.");
        row(v, '(Pop & discard "(")', note);
        row(v, 'Discard ")"', '');
      }
    }
    
    String drain = 'Drain stack to output';
    while (stack.isNotEmpty) {
      String top = stack.removeLast();
      if (!operators.containsKey(top)) throw ArgumentError("No matching right parenthesis.");
      output.add(top);
      row('', '(Pop op)', drain);
      drain = '';
    }
    
    return output.join(" ");
  }

  static bool isNumeric(String str) {
    try {
      int.parse(str);
      return true;
    } catch (e) {
      return false;
    }
  }
}

class OperatorInfo {
  final String symbol;
  final int precedence;
  final bool rightAssociative;

  OperatorInfo(this.symbol, this.precedence, this.rightAssociative);
}

void main() {
  String infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";
  print("For infix expression: '$infix'\n");
  String rpn = ShuntingYard.toPostfix(infix);
  final table = ShuntingYard.table;
  final widths = List.generate(
      5, (i) => table.map((r) => r[i].length).reduce((a, b) => a > b ? a : b));
  print(List.generate(5, (i) {
    final c = table[0][i];
    final pad = widths[i] - c.length;
    return ' ' * (pad ~/ 2) + c + ' ' * (pad - pad ~/ 2);
  }).join(' '));
  for (final r in table.skip(1)) {
    print(List.generate(5, (i) => r[i].padRight(widths[i])).join(' '));
  }
  print("\n The final output RPN is: '$rpn'");
}
