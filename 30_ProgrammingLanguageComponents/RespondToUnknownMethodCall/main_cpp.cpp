// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code's C++ solution only throws from an unimplemented virtual method and does not respond to the call). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C++ has no method-missing hook: methods live in a table of names, and call() answers a name that is not in it.
#include <functional>
#include <iostream>
#include <map>
#include <string>
#include <vector>

class Example {
    std::map<std::string, std::function<void()>> methods;

public:
    Example() {
        methods["foo"] = [] { std::cout << "this is foo\n"; };
        methods["bar"] = [] { std::cout << "this is bar\n"; };
    }
    void call(const std::string& name, const std::vector<std::string>& args = {}) {
        auto it = methods.find(name);
        if (it != methods.end()) {
            it->second();
            return;
        }
        std::cout << "tried to handle unknown method " << name << "\n";
        if (!args.empty()) {
            std::cout << "it had arguments: (";
            for (size_t i = 0; i < args.size(); i++) std::cout << (i ? ", " : "") << "'" << args[i] << "'";
            std::cout << (args.size() == 1 ? "," : "") << ")\n";
        }
    }
};

int main() {
    Example example;
    example.call("foo");
    example.call("bar");
    example.call("grill");
    example.call("ding", {"dong"});
}
