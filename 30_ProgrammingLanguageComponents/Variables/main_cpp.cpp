// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iomanip>
#include <iostream>
#include <string>
#include <variant>

int main() {
    std::variant<int, std::string> example1 = 3;    // RC: auto a = 1;   // int a = 1
    auto example2 = 3.0;
    bool example3 = true;
    std::string example4 = "hello";
    auto show = [&] {
        std::visit([](const auto &v) { std::cout << v; }, example1);
        std::cout << ' ' << std::fixed << std::setprecision(1) << example2 << ' '
                  << (example3 ? "True" : "False") << ' ' << example4 << '\n';
    };
    show();

    example1 = std::string("goodbye");
    show();
    return 0;
}
