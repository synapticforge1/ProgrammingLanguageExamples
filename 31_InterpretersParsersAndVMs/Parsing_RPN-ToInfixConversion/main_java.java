// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added and the per-token trace in main_py's format (D56). See ATTRIBUTION.md.
import java.util.Stack;

public class Main {

    public static void main(String[] args) {
        String[] inputs = {"3 4 2 * 1 5 - 2 3 ^ ^ / +", "1 2 + 3 4 + ^ 5 6 + ^"};
        for (int i = 0; i < inputs.length; i++) {
            if (i > 0) System.out.println();
            String result = postfixToInfix(inputs[i]);
            System.out.printf("Input:  %s%n", inputs[i]);
            System.out.printf("Output: %s%n", result);
        }
    }

    static String postfixToInfix(final String postfix) {

        class Expression {
            final static String ops = "-+/*^";

            String op, ex, rep;
            int prec = 3;

            Expression(String e) {
                ex = e;
                rep = "'" + e + "'";
            }

            Expression(String e1, String e2, String o) {
                ex = String.format("%s %s %s", e1, o, e2);
                op = o;
                prec = ops.indexOf(o) / 2;
            }

            @Override
            public String toString() {
                return ex;
            }
        }

        Stack<Expression> expr = new Stack<>();
        System.out.println("TOKEN  STACK");

        for (String token : postfix.split("\\s+")) {
            char c = token.charAt(0);
            int idx = Expression.ops.indexOf(c);
            if (idx != -1 && token.length() == 1) {

                Expression r = expr.pop();
                Expression l = expr.pop();

                int opPrec = idx / 2;

                if (l.prec < opPrec || (l.prec == opPrec && c == '^'))
                    l.ex = '(' + l.ex + ')';

                if (r.prec < opPrec || (r.prec == opPrec && c != '^'))
                    r.ex = '(' + r.ex + ')';

                Expression n = new Expression(l.ex, r.ex, token);
                n.rep = "Node(" + r.rep + ",'" + token + "'," + l.rep + ")";
                expr.push(n);
            } else {
                expr.push(new Expression(token));
            }
            StringBuilder sb = new StringBuilder();
            for (Expression x : expr) {
                if (sb.length() > 0) sb.append(", ");
                sb.append(x.rep);
            }
            System.out.println(String.format("%-7s", token) + "[" + sb + "]");
        }
        return expr.peek().ex;
    }
}
