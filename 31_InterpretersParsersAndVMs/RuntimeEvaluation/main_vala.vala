// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no Vala solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
class Evaluator : Object {
    private string s;
    private int a;
    private int b;
    private int pos = 0;

    public Evaluator(string s, int a, int b) {
        this.s = s;
        this.a = a;
        this.b = b;
    }

    private char peek() {
        while (pos < s.length && s[pos] == ' ') pos++;
        return pos < s.length ? (char) s[pos] : '\0';
    }

    private int unary() {
        char c = peek();
        if (c == '-') {
            pos++;
            return -unary();
        }
        if (c >= '0' && c <= '9') {
            int n = 0;
            while (pos < s.length && s[pos] >= '0' && s[pos] <= '9') {
                n = n * 10 + (s[pos] - '0');
                pos++;
            }
            return n;
        }
        if (c >= 'a' && c <= 'z') {
            int start = pos;
            while (pos < s.length && s[pos] >= 'a' && s[pos] <= 'z') pos++;
            string name = s.substring(start, pos - start);
            if (name == "abs") {
                if (peek() != '(') error("expected (");
                pos++;
                int v = expr();
                if (peek() != ')') error("expected )");
                pos++;
                return v < 0 ? -v : v;
            }
            if (name == "a") return a;
            if (name == "b") return b;
            error("unknown name %s", name);
        }
        error("unexpected character");
    }

    private int expr() {
        int v = unary();
        while (peek() == '*') {
            pos++;
            v *= unary();
        }
        return v;
    }

    public int run() {
        int v = expr();
        if (peek() != '\0') error("trailing input");
        return v;
    }
}

void main() {
    int a = -5, b = 7;
    print("%d\n", new Evaluator("abs(a * b)", a, b).run());
}
