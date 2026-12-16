// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
import std.stdio;
import std.ascii : isAlpha, isAlphaNum, isDigit;

struct Parser {
    string s;
    size_t pos;
    long[string] env;

    void skip() {
        while (pos < s.length && s[pos] == ' ') pos++;
    }

    long parseAtom() {
        skip();
        if (pos < s.length && isDigit(s[pos])) {
            long v = 0;
            while (pos < s.length && isDigit(s[pos])) v = v * 10 + (s[pos++] - '0');
            return v;
        }
        if (pos < s.length && (isAlpha(s[pos]) || s[pos] == '_')) {
            size_t start = pos;
            while (pos < s.length && (isAlphaNum(s[pos]) || s[pos] == '_')) pos++;
            auto p = s[start .. pos] in env;
            if (p is null) throw new Exception("unbound name");
            return *p;
        }
        if (pos < s.length && s[pos] == '(') {
            pos++;
            long v = parsePower();
            skip();
            if (pos >= s.length || s[pos] != ')') throw new Exception("expected )");
            pos++;
            return v;
        }
        throw new Exception("syntax error");
    }

    // power := atom [ "**" power ]   (right associative)
    long parsePower() {
        long base = parseAtom();
        skip();
        if (pos + 1 < s.length && s[pos] == '*' && s[pos + 1] == '*') {
            pos += 2;
            long e = parsePower();
            long r = 1;
            for (long i = 0; i < e; i++) r *= base;
            return r;
        }
        return base;
    }
}

long evalIn(string code, long[string] env) {
    auto p = Parser(code, 0, env);
    long v = p.parsePower();
    p.skip();
    if (p.pos != code.length) throw new Exception("trailing input");
    return v;
}

long evalWithX(string code, long a, long b) {
    return evalIn(code, ["x": b]) - evalIn(code, ["x": a]);
}

void main() {
    writeln(evalWithX("2 ** x", 3, 5));
}
