// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code's C# section has no standalone program for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C# has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
int a = -5, b = 7;
Console.WriteLine(new Evaluator("abs(a * b)", a, b).Run());

class Evaluator
{
    private readonly string s;
    private readonly int a, b;
    private int pos = 0;

    public Evaluator(string s, int a, int b)
    {
        this.s = s;
        this.a = a;
        this.b = b;
    }

    private char Peek()
    {
        while (pos < s.Length && s[pos] == ' ') pos++;
        return pos < s.Length ? s[pos] : '\0';
    }

    private int Unary()
    {
        char c = Peek();
        if (c == '-')
        {
            pos++;
            return -Unary();
        }
        if (c >= '0' && c <= '9')
        {
            int n = 0;
            while (pos < s.Length && s[pos] >= '0' && s[pos] <= '9')
            {
                n = n * 10 + (s[pos] - '0');
                pos++;
            }
            return n;
        }
        if (c >= 'a' && c <= 'z')
        {
            int start = pos;
            while (pos < s.Length && s[pos] >= 'a' && s[pos] <= 'z') pos++;
            string name = s.Substring(start, pos - start);
            if (name == "abs")
            {
                if (Peek() != '(') throw new InvalidOperationException("expected (");
                pos++;
                int v = Expr();
                if (Peek() != ')') throw new InvalidOperationException("expected )");
                pos++;
                return Math.Abs(v);
            }
            if (name == "a") return a;
            if (name == "b") return b;
            throw new InvalidOperationException("unknown name " + name);
        }
        throw new InvalidOperationException("unexpected character");
    }

    private int Expr()
    {
        int v = Unary();
        while (Peek() == '*')
        {
            pos++;
            v *= Unary();
        }
        return v;
    }

    public int Run()
    {
        int v = Expr();
        if (Peek() != '\0') throw new InvalidOperationException("trailing input");
        return v;
    }
}
