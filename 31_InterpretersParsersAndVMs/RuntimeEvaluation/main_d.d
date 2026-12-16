// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no D solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
import std.stdio;

class Evaluator
{
    string s;
    int a, b;
    size_t pos;

    this(string s, int a, int b)
    {
        this.s = s;
        this.a = a;
        this.b = b;
    }

    char peek()
    {
        while (pos < s.length && s[pos] == ' ') pos++;
        return pos < s.length ? s[pos] : '\0';
    }

    int unary()
    {
        char c = peek();
        if (c == '-')
        {
            pos++;
            return -unary();
        }
        if (c >= '0' && c <= '9')
        {
            int n = 0;
            while (pos < s.length && s[pos] >= '0' && s[pos] <= '9')
            {
                n = n * 10 + (s[pos] - '0');
                pos++;
            }
            return n;
        }
        if (c >= 'a' && c <= 'z')
        {
            size_t start = pos;
            while (pos < s.length && s[pos] >= 'a' && s[pos] <= 'z') pos++;
            string name = s[start .. pos];
            if (name == "abs")
            {
                if (peek() != '(') throw new Exception("expected (");
                pos++;
                int v = expr();
                if (peek() != ')') throw new Exception("expected )");
                pos++;
                return v < 0 ? -v : v;
            }
            if (name == "a") return a;
            if (name == "b") return b;
            throw new Exception("unknown name " ~ name);
        }
        throw new Exception("unexpected character");
    }

    int expr()
    {
        int v = unary();
        while (peek() == '*')
        {
            pos++;
            v *= unary();
        }
        return v;
    }

    int run()
    {
        int v = expr();
        if (peek() != '\0') throw new Exception("trailing input");
        return v;
    }
}

void main()
{
    int a = -5, b = 7;
    writeln(new Evaluator("abs(a * b)", a, b).run());
}
