// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C++ has no reflection before C++26, which this toolchain lacks (D73): the object registers its properties in a
// std::map (name to getter), and the program walks the map, which is ordered by name.
#include <functional>
#include <iostream>
#include <map>
#include <string>

class BaseExample {
public:
    explicit BaseExample(std::string base_prop) : base_prop(std::move(base_prop)) {}
    std::string base_prop;
protected:
    std::string protected_prop = "inherited protected value";
};

class Example : public BaseExample {
public:
    Example(std::string prop1, int prop2, std::string base_prop)
        : BaseExample(std::move(base_prop)), prop1(std::move(prop1)), prop2(prop2) {}
    std::string prop1;
    int prop2;
    std::string prop3() const { return "property without backing field"; }
    std::string prop4() const { return "delegated value"; }

    std::map<std::string, std::function<std::string()>> properties() const {
        return {
            {"base_prop", [this] { return base_prop; }},
            {"private_prop", [this] { return private_prop; }},
            {"prop1", [this] { return prop1; }},
            {"prop2", [this] { return std::to_string(prop2); }},
            {"prop3", [this] { return prop3(); }},
            {"prop4", [this] { return prop4(); }},
            {"protected_prop", [this] { return protected_prop; }},
        };
    }
private:
    std::string private_prop = "private value";
};

int main() {
    Example example("abc", 1, "inherited public value");
    for (const auto &[name, getter] : example.properties()) {
        std::string padded = name;
        padded.resize(std::max<size_t>(13, name.size()), ' ');
        std::cout << padded << " -> " << getter() << "\n";
    }
}
