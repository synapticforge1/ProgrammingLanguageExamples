// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C++ has no reflection: the methods are registered by name in a map, and the method is looked up by its run-time name.
#include <functional>
#include <iostream>
#include <map>
#include <string>

struct Example {
    int foo(int x) const { return 42 + x; }
};

int main() {
    Example example;
    std::map<std::string, std::function<int(int)>> methods;
    methods["foo"] = [&example](int x) { return example.foo(x); };

    std::string name = "foo";
    std::cout << methods.at(name)(5) << "\n";
}
