// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the infix expressions are read from stdin with the shared prompt (an empty line or end of input ends the loop) and converted to the RC code's postfix form by to_postfix(), which is new; std::exception("text") (MSVC only) is std::runtime_error; the table prints in the shared format (0 and 1, " : ").
#include <algorithm>
#include <iostream>
#include <stack>
#include <stdexcept>
#include <string>
#include <sstream>
#include <vector>

struct var {
    char name;
    bool value;
};
std::vector<var> vars;

template<typename T>
T pop(std::stack<T> &s) {
    auto v = s.top();
    s.pop();
    return v;
}

bool is_operator(char c) {
    return c == '&' || c == '|' || c == '!' || c == '^';
}

bool eval_expr(const std::string &expr) {
    std::stack<bool> sob;
    for (auto e : expr) {
        if (e == 'T') {
            sob.push(true);
        } else if (e == 'F') {
            sob.push(false);
        } else {
           auto it = std::find_if(vars.cbegin(), vars.cend(), [e](const var &v) { return v.name == e; });
           if (it != vars.cend()) {
               sob.push(it->value);
           } else {
               switch (e) {
               case '&':
                   sob.push(pop(sob) & pop(sob));
                   break;
               case '|':
                   sob.push(pop(sob) | pop(sob));
                   break;
               case '!':
                   sob.push(!pop(sob));
                   break;
               case '^':
                   sob.push(pop(sob) ^ pop(sob));
                   break;
               default:
                   throw std::runtime_error("Non-conformant character in expression.");
               }
           }
        }
    }
    if (sob.size() != 1) {
        throw std::runtime_error("Stack should contain exactly one element.");
    }
    return sob.top();
}

void set_vars(int pos, const std::string &expr) {
    if (pos > (int)vars.size()) {
        throw std::runtime_error("Argument to set_vars can't be greater than the number of variables.");
    }
    if (pos == (int)vars.size()) {
        for (size_t i = 0; i < vars.size(); i++) {
            std::cout << (i ? " " : "") << (vars[i].value ? '1' : '0');
        }
        std::cout << " : " << (eval_expr(expr) ? '1' : '0') << '\n';
    } else {
        vars[pos].value = false;
        set_vars(pos + 1, expr);
        vars[pos].value = true;
        set_vars(pos + 1, expr);
    }
}

/* removes whitespace and converts to upper case */
std::string process_expr(const std::string &src) {
    std::stringstream expr;

    for (auto c : src) {
        if (!isspace(c)) {
            expr << (char)toupper(c);
        }
    }

    return expr.str();
}

int prec(char c) {
    return c == '&' ? 3 : c == '^' ? 2 : 1;
}

/* new: converts infix (& binds tighter than ^, ^ tighter than |) to the postfix text the RC code evaluates */
std::string to_postfix(const std::string &src) {
    std::string out, ops;
    for (char c : src) {
        if (c == '(') ops.push_back(c);
        else if (c == ')') {
            while (!ops.empty() && ops.back() != '(') { out.push_back(ops.back()); ops.pop_back(); }
            ops.pop_back();
        } else if (is_operator(c)) {
            while (!ops.empty() && ops.back() != '(' && prec(ops.back()) >= prec(c)) { out.push_back(ops.back()); ops.pop_back(); }
            ops.push_back(c);
        } else out.push_back(c);
    }
    while (!ops.empty()) { out.push_back(ops.back()); ops.pop_back(); }
    return out;
}

int main() {
    std::string input;
    while (true) {
        std::cout << "\nBoolean expression: " << std::flush;
        if (!std::getline(std::cin, input)) break;
        const auto first = input.find_first_not_of(" \t\r\n");
        if (first == std::string::npos) break;
        input = input.substr(first, input.find_last_not_of(" \t\r\n") - first + 1);
        auto expr = to_postfix(process_expr(input));

        vars.clear();
        for (auto e : expr) {
            if (!is_operator(e) && e != 'T' && e != 'F') {
                vars.push_back({ e, false });
            }
        }
        std::cout << '\n';
        for (size_t i = 0; i < vars.size(); i++) {
            std::cout << (i ? " " : "") << vars[i].name;
        }
        std::cout << " : " << input << '\n';
        set_vars(0, expr);
    }
    std::cout << "\nThank you\n";
    return 0;
}
