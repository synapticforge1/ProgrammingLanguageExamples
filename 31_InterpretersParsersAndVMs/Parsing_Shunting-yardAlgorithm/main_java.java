// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.List;
import java.util.Stack;

public class Main {
    // the steps: token, action, RPN output, operator stack, notes
    static final List<String[]> table = new ArrayList<>();
    static final String ops = "-+/*^";

    public static void main(String[] args) {
        String infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";
        table.add(new String[] {"TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"});
        System.out.printf("For infix expression: '%s'%n%n", infix);
        String postfix = infixToPostfix(infix);
        int[] widths = new int[5];
        for (String[] r : table)
            for (int i = 0; i < 5; i++)
                widths[i] = Math.max(widths[i], r[i].length());
        StringBuilder line = new StringBuilder();
        for (int i = 0; i < 5; i++) {
            int pad = widths[i] - table.get(0)[i].length();
            if (i > 0) line.append(' ');
            line.append(" ".repeat(pad / 2)).append(table.get(0)[i]).append(" ".repeat(pad - pad / 2));
        }
        System.out.println(line);
        for (String[] r : table.subList(1, table.size())) {
            line.setLength(0);
            for (int i = 0; i < 5; i++) {
                if (i > 0) line.append(' ');
                line.append(r[i]).append(" ".repeat(widths[i] - r[i].length()));
            }
            System.out.println(line);
        }
        System.out.printf("%n The final output RPN is: '%s'%n", postfix.trim());
    }

    static void row(String v, String action, String note, StringBuilder sb, Stack<Integer> s) {
        StringBuilder st = new StringBuilder();
        for (int x : s) {
            if (st.length() > 0) st.append(' ');
            st.append(x == -2 ? "(" : String.valueOf(ops.charAt(x)));
        }
        table.add(new String[] {v, action, sb.toString().trim(), st.toString(), note});
    }

    static String infixToPostfix(String infix) {
        /* To find out the precedence, we take the index of the
           token in the ops string and divide by 2 (rounding down). 
           This will give us: 0, 0, 1, 1, 2 */
        StringBuilder sb = new StringBuilder();
        Stack<Integer> s = new Stack<>();

        for (String token : infix.split("\\s")) {
            if (token.isEmpty())
                continue;
            char c = token.charAt(0);
            int idx = ops.indexOf(c);

            // check for operator
            if (idx != -1) {
                String v = token, note = "Pop ops from stack to output";
                if (s.isEmpty()) {
                    s.push(idx);
                    row(v, "Push op token to stack", "", sb, s);
                }
                else {
                    while (!s.isEmpty()) {
                        int prec2 = s.peek() / 2;
                        int prec1 = idx / 2;
                        if (prec2 > prec1 || (prec2 == prec1 && c != '^')) {
                            sb.append(ops.charAt(s.pop())).append(' ');
                            row(v, "(Pop op)", note, sb, s);
                            v = note = "";
                        }
                        else break;
                    }
                    s.push(idx);
                    row(v, "Push op token to stack", "", sb, s);
                }
            } 
            else if (c == '(') {
                s.push(-2); // -2 stands for '('
                row(token, "Push op token to stack", "", sb, s);
            } 
            else if (c == ')') {
                String v = token, note = "Pop ops from stack to output";
                // until '(' on stack, pop operators.
                while (s.peek() != -2) {
                    sb.append(ops.charAt(s.pop())).append(' ');
                    row(v, "(Pop op)", note, sb, s);
                    v = note = "";
                }
                s.pop();
                row(v, "(Pop & discard \"(\")", note, sb, s);
                row(v, "Discard \")\"", "", sb, s);
            }
            else {
                sb.append(token).append(' ');
                row(token, "Add number to output", "", sb, s);
            }
        }
        String note = "Drain stack to output";
        while (!s.isEmpty()) {
            sb.append(ops.charAt(s.pop())).append(' ');
            row("", "(Pop op)", note, sb, s);
            note = "";
        }
        return sb.toString();
    }
}
