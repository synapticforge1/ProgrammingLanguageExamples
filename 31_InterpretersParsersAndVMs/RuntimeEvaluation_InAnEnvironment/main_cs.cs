// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C# has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
using System;
using System.Collections.Generic;

static long EvalIn(string code, Dictionary<string, long> env)
{
    return new Parser(code, env).Run();
}

static long EvalWithX(string code, long a, long b)
{
    return EvalIn(code, new Dictionary<string, long> { ["x"] = b }) - EvalIn(code, new Dictionary<string, long> { ["x"] = a });
}

Console.WriteLine(EvalWithX("2 ** x", 3, 5));

class Parser
{
    private readonly string s;
    private readonly Dictionary<string, long> env;
    private int pos = 0;

    public Parser(string s, Dictionary<string, long> env)
    {
        this.s = s;
        this.env = env;
    }

    public long Run()
    {
        long v = ParsePower();
        Skip();
        if (pos != s.Length) throw new InvalidOperationException("trailing input");
        return v;
    }

    private void Skip()
    {
        while (pos < s.Length && s[pos] == ' ') pos++;
    }

    private long ParseAtom()
    {
        Skip();
        if (pos < s.Length && char.IsAsciiDigit(s[pos]))
        {
            long v = 0;
            while (pos < s.Length && char.IsAsciiDigit(s[pos])) v = v * 10 + (s[pos++] - '0');
            return v;
        }
        if (pos < s.Length && (char.IsAsciiLetter(s[pos]) || s[pos] == '_'))
        {
            int start = pos;
            while (pos < s.Length && (char.IsAsciiLetterOrDigit(s[pos]) || s[pos] == '_')) pos++;
            if (!env.TryGetValue(s.Substring(start, pos - start), out long v)) throw new InvalidOperationException("unbound name");
            return v;
        }
        if (pos < s.Length && s[pos] == '(')
        {
            pos++;
            long v = ParsePower();
            Skip();
            if (pos >= s.Length || s[pos] != ')') throw new InvalidOperationException("expected )");
            pos++;
            return v;
        }
        throw new InvalidOperationException("syntax error");
    }

    // power := atom [ "**" power ]   (right associative)
    private long ParsePower()
    {
        long baseValue = ParseAtom();
        Skip();
        if (string.CompareOrdinal(s, pos, "**", 0, 2) == 0)
        {
            pos += 2;
            long e = ParsePower();
            long r = 1;
            for (long i = 0; i < e; i++) r *= baseValue;
            return r;
        }
        return baseValue;
    }
}
