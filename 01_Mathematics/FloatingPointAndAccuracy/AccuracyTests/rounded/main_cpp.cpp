// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
// std::round() sends a half away from zero: 2.5 gives 3, -2.5 gives -3.
// Note (C++): << shows 6 significant digits, so the 10 digits kept here do not all show; std::setprecision(17) shows
// every digit, and std::println("{}", x) (C++23) as many as the number needs.
#include <cmath>
#include <iostream>

double sciround(double value, int sigfigs) {
    if (value == 0) return 0;
    const int sign = value < 0 ? -1 : 1;
    const double abs_value = std::abs(value);
    const int exponent = static_cast<int>(std::floor(std::log10(abs_value) + 1));
    const auto sigfigp1 = static_cast<long long>(std::trunc(abs_value * std::pow(10, sigfigs - exponent + 1))) -
                          static_cast<long long>(std::trunc(abs_value * std::pow(10, sigfigs - exponent))) * 10;
    const auto sigfig = static_cast<long long>(std::trunc(abs_value * std::pow(10, sigfigs - exponent))) -
                        static_cast<long long>(std::trunc(abs_value * std::pow(10, sigfigs - exponent - 1))) * 10;
    const double wholenumber = sigfigp1 == 5 && sigfig % 2 == 0
        ? std::floor(abs_value * std::pow(10, sigfigs - exponent))
        : std::round(abs_value * std::pow(10, sigfigs - exponent));
    return sign * wholenumber / std::pow(10, sigfigs - exponent);
}

int main() {
    const int digt = 10;
    const int numerators[] = {
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
    };
    for (int num : numerators) {
        std::cout << sciround(num / 9.0, digt) << '\n';
        if (num <= 18) std::cout << sciround(num / 7.0, digt) << '\n';
    }
}
