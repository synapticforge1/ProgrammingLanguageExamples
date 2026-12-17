// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated to print no uninitialised memory (its output is nondeterministic): std::optional says whether a value exists. See ATTRIBUTION.md.
// C++ has no undefined-value test for a plain int (reading one is undefined behaviour); std::optional is the
// standard way to model "no value".
#include <iostream>
#include <optional>
#include <string>
#include <variant>

using Value = std::variant<std::string, int>;

static void check(const std::optional<Value>& name, const char* which)
{
    if (!name.has_value())
        std::cout << "name is undefined at " << which << " check\n";
}

int main()
{
    std::optional<Value> name;
    check(name, "first");

    name = std::string("Chocolate");
    check(name, "second");

    name.reset();
    check(name, "third");

    name = 42;
    check(name, "fourth");

    std::cout << "Done\n";
    return 0;
}
