// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
#include <cstdlib>
#include <fstream>
#include <functional>
#include <iostream>
#include <map>
#include <optional>
#include <sstream>
#include <string>
#include <vector>

const int MAX_INCLUDE_DEPTH = 5;

std::map<std::string, std::string> constants;
std::map<std::string, std::pair<std::vector<std::string>, std::string>> macros;
std::string out;

bool is_word(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_'; }
bool is_ident_start(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'; }
bool is_param_char(char c) { return is_word(c) || c == '.' || c == ',' || c == ' ' || c == '\t'; }

[[noreturn]] void fail(const std::string &message) {
    std::cerr << message << "\n";
    std::exit(1);
}

// #include "file" -> file name
std::optional<std::string> match_include(const std::string &line) {
    if (line.rfind("#include", 0) != 0) return std::nullopt;
    size_t i = 8, n = line.size();
    if (i >= n || (line[i] != ' ' && line[i] != '\t')) return std::nullopt;
    while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
    if (i >= n || line[i] != '"') return std::nullopt;
    size_t b = ++i;
    if (i >= n || !is_ident_start(line[i])) return std::nullopt;
    while (i < n && (is_word(line[i]) || line[i] == '.' || line[i] == '/')) i++;
    if (i >= n || line[i] != '"') return std::nullopt;
    std::string name = line.substr(b, i - b);
    i++;
    while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
    if (i != n) return std::nullopt;
    return name;
}

struct Define {
    std::string name;
    std::optional<std::string> params;
    std::string expr;
};

// #define NAME EXPR or #define NAME(PARAMS) EXPR
std::optional<Define> match_define(const std::string &line) {
    if (line.rfind("#define", 0) != 0) return std::nullopt;
    size_t i = 7, n = line.size();
    if (i >= n || (line[i] != ' ' && line[i] != '\t')) return std::nullopt;
    while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
    if (i >= n || !is_ident_start(line[i])) return std::nullopt;
    size_t b = i;
    while (i < n && is_word(line[i])) i++;
    Define d;
    d.name = line.substr(b, i - b);
    if (i < n && line[i] == '(') {
        size_t pb = ++i;
        while (i < n && is_param_char(line[i])) i++;
        if (i >= n || line[i] != ')') return std::nullopt;
        d.params = line.substr(pb, i - pb);
        i++;
    }
    if (i >= n || line[i] != ' ') return std::nullopt;
    while (i < n && line[i] == ' ') i++;
    d.expr = line.substr(i);
    return d;
}

std::string trim(const std::string &s) {
    size_t a = 0, b = s.size();
    while (a < b && (s[a] == ' ' || s[a] == '\t' || s[a] == '\r' || s[a] == '\n')) a++;
    while (b > a && (s[b - 1] == ' ' || s[b - 1] == '\t' || s[b - 1] == '\r' || s[b - 1] == '\n')) b--;
    return s.substr(a, b - a);
}

std::vector<std::string> parse_parameters(const std::string &params) {
    std::vector<std::string> parts;
    size_t p = 0;
    for (;;) {
        size_t q = params.find(',', p);
        if (q == std::string::npos) {
            parts.push_back(trim(params.substr(p)));
            break;
        }
        parts.push_back(trim(params.substr(p, q - p)));
        p = q + 1;
    }
    return parts;
}

// Replaces whole words by f(word), or keeps the word when f gives nothing.
std::string map_words(const std::string &text, const std::function<std::optional<std::string>(const std::string &)> &f) {
    std::string res;
    for (size_t i = 0; i < text.size();) {
        if (is_word(text[i])) {
            size_t j = i;
            while (j < text.size() && is_word(text[j])) j++;
            std::string w = text.substr(i, j - i);
            auto r = f(w);
            res += r ? *r : w;
            i = j;
        } else {
            res += text[i++];
        }
    }
    return res;
}

std::string expand_call(const std::string &name, const std::string &param_text, const std::string &original) {
    auto args = parse_parameters(param_text);
    auto it = macros.find(name);
    if (it == macros.end() || args.size() != it->second.first.size()) return original;
    const auto &params = it->second.first;
    std::string body = map_words(it->second.second, [&](const std::string &w) -> std::optional<std::string> {
        for (size_t k = params.size(); k-- > 0;)
            if (params[k] == w) return args[k];
        return std::nullopt;
    });
    return map_words(body, [&](const std::string &w) -> std::optional<std::string> {
        auto c = constants.find(w);
        if (c == constants.end()) return std::nullopt;
        return c->second;
    });
}

std::string expand_literal(const std::string &text) {
    std::string res;
    size_t n = text.size();
    for (size_t i = 0; i < n;) {
        if (text[i] == '#') {
            size_t j = i + 1;
            if (j < n && is_ident_start(text[j])) {
                while (j < n && is_word(text[j])) j++;
                std::string name = text.substr(i + 1, j - i - 1);
                if (j < n && text[j] == '(') {
                    size_t b = ++j;
                    while (j < n && is_param_char(text[j])) j++;
                    if (j + 1 < n && text[j] == ')' && text[j + 1] == '#') {
                        res += expand_call(name, text.substr(b, j - b), text.substr(i, j + 2 - i));
                        i = j + 2;
                        continue;
                    }
                }
            }
            res += '#';
            i++;
        } else {
            res += text[i++];
        }
    }
    return res;
}

std::string read_file(const std::string &name) {
    std::ifstream f(name, std::ios::binary);
    if (!f) fail("cannot open " + name);
    std::stringstream ss;
    ss << f.rdbuf();
    return ss.str();
}

void preprocess(const std::string &source, int depth) {
    std::vector<std::string> lines;
    size_t p = 0;
    for (;;) {
        size_t q = source.find('\n', p);
        if (q == std::string::npos) {
            lines.push_back(source.substr(p));
            break;
        }
        lines.push_back(source.substr(p, q - p));
        p = q + 1;
    }
    bool ends_with_newline = !source.empty() && source.back() == '\n';
    if (lines.back().empty()) lines.pop_back();
    for (size_t n = 0; n < lines.size(); n++) {
        const std::string &line = lines[n];
        if (auto inc = match_include(line)) {
            if (depth + 1 > MAX_INCLUDE_DEPTH) fail("maximum include depth reached");
            preprocess(read_file(*inc), depth + 1);
            continue;
        }
        if (auto def = match_define(line)) {
            if (!def->params) {
                if (constants.count(def->name)) fail("illegal constant redefinition '" + def->name + "'");
                constants[def->name] = def->expr;
            } else {
                if (macros.count(def->name)) fail("illegal macro redefinition '" + def->name + "'");
                macros[def->name] = {parse_parameters(*def->params), def->expr};
            }
            continue;
        }
        out += expand_literal(line);
        if (n + 1 < lines.size() || ends_with_newline) out += '\n';
    }
}

int main(int argc, char **argv) {
    std::string infile = argc > 1 ? argv[1] : "rsc/input.txt";
    preprocess(read_file(infile), 0);
    std::cout << out;
    return 0;
}
