// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C++ has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
#include <cctype>
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>

using Environment = std::map<std::string, long long>;

class Parser {
public:
    Parser(const std::string &code, const Environment &env) : s(code), env(env) {}

    long long run() {
        long long v = parsePower();
        skip();
        if (pos != s.size()) throw std::runtime_error("trailing input");
        return v;
    }

private:
    const std::string &s;
    const Environment &env;
    size_t pos = 0;

    void skip() { while (pos < s.size() && s[pos] == ' ') pos++; }

    long long parseAtom() {
        skip();
        if (pos < s.size() && std::isdigit((unsigned char)s[pos])) {
            long long v = 0;
            while (pos < s.size() && std::isdigit((unsigned char)s[pos])) v = v * 10 + (s[pos++] - '0');
            return v;
        }
        if (pos < s.size() && (std::isalpha((unsigned char)s[pos]) || s[pos] == '_')) {
            size_t start = pos;
            while (pos < s.size() && (std::isalnum((unsigned char)s[pos]) || s[pos] == '_')) pos++;
            auto it = env.find(s.substr(start, pos - start));
            if (it == env.end()) throw std::runtime_error("unbound name");
            return it->second;
        }
        if (pos < s.size() && s[pos] == '(') {
            pos++;
            long long v = parsePower();
            skip();
            if (pos >= s.size() || s[pos] != ')') throw std::runtime_error("expected )");
            pos++;
            return v;
        }
        throw std::runtime_error("syntax error");
    }

    // power := atom [ "**" power ]   (right associative)
    long long parsePower() {
        long long base = parseAtom();
        skip();
        if (s.compare(pos, 2, "**") == 0) {
            pos += 2;
            long long e = parsePower(), r = 1;
            for (long long i = 0; i < e; i++) r *= base;
            return r;
        }
        return base;
    }
};

long long evalIn(const std::string &code, const Environment &env) { return Parser(code, env).run(); }

long long evalWithX(const std::string &code, long long a, long long b) {
    return evalIn(code, {{"x", b}}) - evalIn(code, {{"x", a}});
}

int main() {
    std::cout << evalWithX("2 ** x", 3, 5) << "\n";
    return 0;
}
