// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (the Rosetta Code Java solution compiles a class with javax.tools and is not used here). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Java has no eval for expressions, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
public class Main {
    private final String s;
    private final int a, b;
    private int pos = 0;

    Main(String s, int a, int b) {
        this.s = s;
        this.a = a;
        this.b = b;
    }

    private char peek() {
        while (pos < s.length() && s.charAt(pos) == ' ') pos++;
        return pos < s.length() ? s.charAt(pos) : '\0';
    }

    private int unary() {
        char c = peek();
        if (c == '-') {
            pos++;
            return -unary();
        }
        if (c >= '0' && c <= '9') {
            int n = 0;
            while (pos < s.length() && s.charAt(pos) >= '0' && s.charAt(pos) <= '9') {
                n = n * 10 + (s.charAt(pos) - '0');
                pos++;
            }
            return n;
        }
        if (c >= 'a' && c <= 'z') {
            int start = pos;
            while (pos < s.length() && s.charAt(pos) >= 'a' && s.charAt(pos) <= 'z') pos++;
            String name = s.substring(start, pos);
            switch (name) {
                case "abs": {
                    if (peek() != '(') throw new IllegalStateException("expected (");
                    pos++;
                    int v = expr();
                    if (peek() != ')') throw new IllegalStateException("expected )");
                    pos++;
                    return Math.abs(v);
                }
                case "a":
                    return a;
                case "b":
                    return b;
                default:
                    throw new IllegalStateException("unknown name " + name);
            }
        }
        throw new IllegalStateException("unexpected character");
    }

    private int expr() {
        int v = unary();
        while (peek() == '*') {
            pos++;
            v *= unary();
        }
        return v;
    }

    int run() {
        int v = expr();
        if (peek() != '\0') throw new IllegalStateException("trailing input");
        return v;
    }

    public static void main(String[] args) {
        int a = -5, b = 7;
        System.out.println(new Main("abs(a * b)", a, b).run());
    }
}
