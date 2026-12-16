// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no C++ solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C++ has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
#include <cctype>
#include <iostream>
#include <stdexcept>
#include <string>

class Evaluator {
    std::string s;
    std::size_t pos = 0;
    int a, b;

    char peek() {
        while (pos < s.size() && s[pos] == ' ') pos++;
        return pos < s.size() ? s[pos] : '\0';
    }
    int unary() {
        char c = peek();
        if (c == '-') {
            pos++;
            return -unary();
        }
        if (std::isdigit(static_cast<unsigned char>(c))) {
            int n = 0;
            while (pos < s.size() && std::isdigit(static_cast<unsigned char>(s[pos]))) n = n * 10 + (s[pos++] - '0');
            return n;
        }
        if (std::isalpha(static_cast<unsigned char>(c))) {
            std::string name;
            while (pos < s.size() && std::isalpha(static_cast<unsigned char>(s[pos]))) name += s[pos++];
            if (name == "abs") {
                if (peek() != '(') throw std::runtime_error("expected (");
                pos++;
                int v = expr();
                if (peek() != ')') throw std::runtime_error("expected )");
                pos++;
                return v < 0 ? -v : v;
            }
            if (name == "a") return a;
            if (name == "b") return b;
            throw std::runtime_error("unknown name " + name);
        }
        throw std::runtime_error("unexpected character");
    }
    int expr() {
        int v = unary();
        while (peek() == '*') {
            pos++;
            v *= unary();
        }
        return v;
    }

public:
    Evaluator(std::string src, int a, int b) : s(std::move(src)), a(a), b(b) {}
    int run() {
        int v = expr();
        if (peek() != '\0') throw std::runtime_error("trailing input");
        return v;
    }
};

int main() {
    int a = -5, b = 7;
    std::cout << Evaluator("abs(a * b)", a, b).run() << "\n";
    return 0;
}
