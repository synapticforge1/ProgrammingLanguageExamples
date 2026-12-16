// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Transliterated from main_go.go (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C++ (standard) has no interactive mode (REPL); this program defines f(a, b, sep) and prints the result of
// f("Rosetta", "Code", ":"), which is Rosetta::Code.
#include <iostream>
#include <string>

std::string f(const std::string& a, const std::string& b, const std::string& sep) {
    return a + sep + sep + b;
}

int main() {
    std::cout << f("Rosetta", "Code", ":") << "\n";
}
