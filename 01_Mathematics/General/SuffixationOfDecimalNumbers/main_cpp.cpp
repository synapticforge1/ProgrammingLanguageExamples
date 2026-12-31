// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Transliterated from main_py.py (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>
#include <iostream>
#include <optional>
#include <string>
#include <vector>

static const std::vector<std::string> SUFFIXES = {"", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol"};

std::string suffize(std::string num, std::optional<int> digits = std::nullopt, int base = 10) {
    int exponent_distance = base == 2 ? 10 : 3;
    std::string clean;
    for (char c : num)
        if (c != ',' && c != ' ') clean += c;
    std::string sign;
    if (clean[0] == '+' || clean[0] == '-') {
        sign = clean.substr(0, 1);
        clean = clean.substr(1);
    }
    double value = std::fabs(std::strtod(clean.c_str(), nullptr));
    int suffix_index = 0;
    if (base == 10 && value >= 1e100) {
        suffix_index = 13;
        value /= 1e100;
    } else if (value > 1) {
        double magnitude = std::floor(std::log(value) / std::log((double)base));
        suffix_index = std::min((int)std::floor(magnitude / exponent_distance), 12);
        value /= std::pow((double)base, exponent_distance * suffix_index);
    }
    std::string num_str;
    if (digits) {
        num_str = std::format("{:.{}f}", value, *digits);
    } else {
        num_str = std::format("{:.3f}", value);
        while (!num_str.empty() && num_str.back() == '0') num_str.pop_back();
        while (!num_str.empty() && num_str.back() == '.') num_str.pop_back();
    }
    return sign + num_str + SUFFIXES[suffix_index] + (base == 2 ? "i" : "");
}

struct Test {
    std::string num;
    std::optional<int> digits;
    std::optional<int> base;
};

int main() {
    std::vector<Test> tests = {
        {"87,654,321", std::nullopt, std::nullopt},
        {"-998,877,665,544,332,211,000", 3, std::nullopt},
        {"+112,233", 0, std::nullopt},
        {"16,777,216", 1, std::nullopt},
        {"456,789,100,000,000", 2, std::nullopt},
        {"456,789,100,000,000", 2, 10},
        {"456,789,100,000,000", 5, 2},
        {"456,789,100,000.000e+00", 0, 10},
        {"+16777216", std::nullopt, 2},
        {"1.2e101", std::nullopt, std::nullopt},
    };
    for (const auto& t : tests) {
        std::string label = t.num;
        if (t.digits || t.base) label += " " + (t.digits ? std::to_string(*t.digits) : std::string("None"));
        if (t.base) label += " " + std::to_string(*t.base);
        std::cout << label << " : " << suffize(t.num, t.digits, t.base.value_or(10)) << "\n";
    }
}
