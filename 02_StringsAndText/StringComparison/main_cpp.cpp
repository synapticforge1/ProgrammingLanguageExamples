// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>

std::string show(const std::string &s) { return "'" + s + "'"; }
template <typename T> std::string show(const T &v) { return std::to_string(v); }

template <typename T>
void demo_compare(const T &a, const T &b) {
    std::cout << '\n';
    if (a < b)  std::cout << show(a) << " is strictly less than " << show(b) << '\n';
    if (a <= b) std::cout << show(a) << " is less than or equal to " << show(b) << '\n';
    if (a > b)  std::cout << show(a) << " is strictly greater than " << show(b) << '\n';
    if (a >= b) std::cout << show(a) << " is greater than or equal to " << show(b) << '\n';
    if (a == b) std::cout << show(a) << " is equal to " << show(b) << '\n';
    if (a != b) std::cout << show(a) << " is not equal to " << show(b) << '\n';
}

int main() {
    demo_compare<std::string>("YUP", "YUP");
    demo_compare<std::string>("BALL", "BELL");
    demo_compare<std::string>("24", "123");
    demo_compare<int>(24, 123);
    demo_compare<int>(5, 5);
    return 0;
}
