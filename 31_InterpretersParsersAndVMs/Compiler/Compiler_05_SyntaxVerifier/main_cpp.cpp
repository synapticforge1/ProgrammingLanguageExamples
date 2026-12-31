// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from argv[1] when given, otherwise rsc/input.txt; an exception replaces C's longjmp.
#include <cctype>
#include <cstdio>
#include <fstream>
#include <string>

static std::string src; // the statement being checked
static size_t pos;      // current position in it

struct Failed {};

static char ch(size_t i) { return i < src.size() ? src[i] : '\0'; }
static bool alnum(char c) { return std::isalnum(static_cast<unsigned char>(c)) != 0; }
static bool at(char c) { if (ch(pos) == c) { ++pos; return true; } return false; }
static bool test(const std::string& s) {
    return src.compare(pos, s.size(), s) == 0 && !alnum(ch(pos + s.size())) && ch(pos + s.size()) != '_';
}
static bool is(const std::string& s) { if (test(s)) { pos += s.size(); return true; } return false; }

[[noreturn]] static void error(const char* message) {
    std::printf("false  %s\n%*s^ %s\n", src.c_str(), static_cast<int>(pos) + 7, "", message);
    throw Failed();
}

static void skipSpace() { while (std::isspace(static_cast<unsigned char>(ch(pos)))) ++pos; }

static void expr(int level) {
    skipSpace();
    if (at('(')) {
        expr(0);
        if (!at(')')) error("missing close paren");
    } else if (level <= 4 && is("not")) {
        expr(6);
    } else if (test("or") || test("and") || test("not")) {
        error("expected a primary, found an operator");
    } else if (std::isdigit(static_cast<unsigned char>(ch(pos)))) {
        while (std::isdigit(static_cast<unsigned char>(ch(pos)))) ++pos;
    } else if (std::isalpha(static_cast<unsigned char>(ch(pos)))) {
        while (alnum(ch(pos)) || ch(pos) == '_') ++pos;
    } else {
        error("expected a primary");
    }

    for (;;) { // then look for zero or more valid following operators
        skipSpace();
        if (level <= 2 && is("or")) expr(3);
        else if (level <= 3 && is("and")) expr(4);
        else if (level <= 4 && (at('=') || at('<'))) expr(5);
        else if (level == 5 && (ch(pos) == '=' || ch(pos) == '<')) error("non-associative");
        else if (level <= 6 && (at('+') || at('-'))) expr(7);
        else if (level <= 7 && (at('*') || at('/'))) expr(8);
        else break;
    }
}

static void parse(const std::string& source) {
    src = source;
    pos = 0;
    try {
        expr(0);
        if (pos < src.size()) error("unexpected character following valid parse");
        std::printf(" true  %s\n", src.c_str());
    } catch (const Failed&) {
    }
}

int main(int argc, char* argv[]) {
    std::ifstream in(argc > 1 ? argv[1] : "rsc/input.txt");
    std::string line;
    while (std::getline(in, line)) {
        while (!line.empty() && (line.back() == '\r' || line.back() == '\n')) line.pop_back();
        if (!line.empty()) parse(line);
    }
    return 0;
}
