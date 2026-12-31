// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
// uses std::pow; a Decimal base raises on 0 ** 0 (Python's decimal does), printed as <Exception raised>.
// Rosetta Code's std::complex line is dropped: its result is not the shared output.
#include <cmath>
#include <format>
#include <iostream>
#include <stdexcept>
#include <string>

static std::string decimal_pow(double base, int exponent)
{
    if (base == 0.0 && exponent == 0) throw std::runtime_error("InvalidOperation");
    return "0";
}

int main()
{
    const char *label[6] = {"0", "0.0", "0", "0", "-0.0", "-0.0"};
    const bool decimal[6] = {false, false, true, false, false, true};
    const double value[6] = {0.0, 0.0, 0.0, 0.0, -0.0, -0.0};
    for (int i = 0; i < 6; i++) {
        for (int j = 0; j < 6; j++) {
            std::string ans;
            try {
                if (!decimal[i]) ans = std::format("{:.1f}", std::pow(value[i], value[j]));
                else ans = decimal_pow(value[i], static_cast<int>(value[j]));
            } catch (const std::exception &) {
                ans = "<Exception raised>";
            }
            std::cout << std::format("{:>5} ** {:<5} =   {}\n", label[i], label[j], ans);
        }
    }
    return 0;
}
