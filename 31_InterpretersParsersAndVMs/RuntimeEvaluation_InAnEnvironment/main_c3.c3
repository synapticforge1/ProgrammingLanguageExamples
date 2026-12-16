// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
import std::io;

struct Binding
{
    String name;
    long value;
}

struct Parser
{
    String s;
    usz pos;
    Binding[] env;
}

fn void Parser.skip(&self)
{
    while (self.pos < self.s.len && self.s[self.pos] == ' ')
    {
        self.pos++;
    }
}

fn long Parser.parse_atom(&self)
{
    self.skip();
    if (self.pos < self.s.len && self.s[self.pos].is_digit())
    {
        long v = 0;
        while (self.pos < self.s.len && self.s[self.pos].is_digit())
        {
            v = v * 10 + (long)(self.s[self.pos] - '0');
            self.pos++;
        }
        return v;
    }
    if (self.pos < self.s.len && (self.s[self.pos].is_alpha() || self.s[self.pos] == '_'))
    {
        usz start = self.pos;
        while (self.pos < self.s.len && (self.s[self.pos].is_alnum() || self.s[self.pos] == '_'))
        {
            self.pos++;
        }
        String name = self.s[start:self.pos - start];
        foreach (b : self.env)
        {
            if (b.name == name) return b.value;
        }
        abort("unbound name");
    }
    if (self.pos < self.s.len && self.s[self.pos] == '(')
    {
        self.pos++;
        long v = self.parse_power();
        self.skip();
        if (self.pos >= self.s.len || self.s[self.pos] != ')') abort("expected )");
        self.pos++;
        return v;
    }
    abort("syntax error");
}

// power := atom [ "**" power ]   (right associative)
fn long Parser.parse_power(&self)
{
    long base_value = self.parse_atom();
    self.skip();
    if (self.pos + 1 < self.s.len && self.s[self.pos] == '*' && self.s[self.pos + 1] == '*')
    {
        self.pos += 2;
        long e = self.parse_power();
        long r = 1;
        for (long i = 0; i < e; i++)
        {
            r *= base_value;
        }
        return r;
    }
    return base_value;
}

fn long eval_in(String code, Binding[] env)
{
    Parser p = { .s = code, .pos = 0, .env = env };
    long v = p.parse_power();
    p.skip();
    if (p.pos != code.len) abort("trailing input");
    return v;
}

fn long eval_with_x(String code, long a, long b)
{
    Binding[1] env_a = { { "x", a } };
    Binding[1] env_b = { { "x", b } };
    return eval_in(code, &env_b) - eval_in(code, &env_a);
}

fn void main()
{
    io::printfn("%d", eval_with_x("2 ** x", 3, 5));
}
