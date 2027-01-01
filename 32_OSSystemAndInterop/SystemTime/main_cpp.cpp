// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
#include <chrono>
#include <ctime> //for conversion std::gmtime()
#include <iomanip>
#include <iostream>

int main() {
    auto timenow = std::chrono::system_clock::to_time_t(std::chrono::system_clock::now());
    std::tm utc = *std::gmtime(&timenow);
    std::cerr << std::put_time(&utc, "%Y-%m-%d %H:%M:%S UTC") << std::endl;
    int year = utc.tm_year + 1900;
    std::cout << "System time read: year >= 2025: " << (year >= 2025 ? "true" : "false") << std::endl;
}
