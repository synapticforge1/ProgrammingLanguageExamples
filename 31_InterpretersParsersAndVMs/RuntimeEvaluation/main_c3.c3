// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no C3 solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
import std::io;

String src;
usz pos;
int va, vb;

fn char peek()
{
    while (pos < src.len && src[pos] == ' ') pos++;
    return pos < src.len ? src[pos] : 0;
}

fn bool is_digit(char c) => c >= '0' && c <= '9';
fn bool is_alpha(char c) => c >= 'a' && c <= 'z';

fn int unary()
{
    char c = peek();
    if (c == '-')
    {
        pos++;
        return -unary();
    }
    if (is_digit(c))
    {
        int n = 0;
        while (pos < src.len && is_digit(src[pos]))
        {
            n = n * 10 + (src[pos] - '0');
            pos++;
        }
        return n;
    }
    if (is_alpha(c))
    {
        usz start = pos;
        while (pos < src.len && is_alpha(src[pos])) pos++;
        String name = src[start:pos - start];
        if (name == "abs")
        {
            assert(peek() == '(', "expected (");
            pos++;
            int v = expr();
            assert(peek() == ')', "expected )");
            pos++;
            return v < 0 ? -v : v;
        }
        if (name == "a") return va;
        if (name == "b") return vb;
        unreachable("unknown name");
    }
    unreachable("unexpected character");
}

fn int expr()
{
    int v = unary();
    while (peek() == '*')
    {
        pos++;
        v *= unary();
    }
    return v;
}

fn int evaluate(String text, int a, int b)
{
    src = text;
    pos = 0;
    va = a;
    vb = b;
    int v = expr();
    assert(peek() == 0, "trailing input");
    return v;
}

fn void main()
{
    int a = -5;
    int b = 7;
    io::printfn("%d", evaluate("abs(a * b)", a, b));
}
