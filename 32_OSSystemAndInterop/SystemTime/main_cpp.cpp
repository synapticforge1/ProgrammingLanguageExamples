// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
#include <chrono>
#include <ctime> //for conversion std::ctime()
#include <iostream>

int main() {
    auto timenow = std::chrono::system_clock::to_time_t(std::chrono::system_clock::now());
    std::cerr << std::ctime(&timenow) << std::endl;
    int year = std::localtime(&timenow)->tm_year + 1900;
    std::cout << "System time read: year >= 2025: " << (year >= 2025 ? "true" : "false") << std::endl;
}
