// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_py.py (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <iostream>
#include <string>

std::string x = "From global scope";

void outerfunc() {
    std::string x = "From scope at outerfunc";

    auto scoped_local = [] {
        std::string x = "scope local";
        return "scoped_local scope gives x = " + x;
    };
    std::cout << scoped_local() << "\n";

    auto scoped_nonlocal = [&x] { return "scoped_nonlocal scope gives x = " + x; };   // captures outerfunc's x
    std::cout << scoped_nonlocal() << "\n";

    auto scoped_global = [] { return "scoped_global scope gives x = " + ::x; };       // ::x names the global
    std::cout << scoped_global() << "\n";

    auto scoped_notdefinedlocally = [&] { return "scoped_notdefinedlocally scope gives x = " + x; };
    std::cout << scoped_notdefinedlocally() << "\n";
}

int main() {
    outerfunc();
}
