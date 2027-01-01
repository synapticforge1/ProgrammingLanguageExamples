// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
#include <algorithm>
#include <array>
#include <chrono>
#include <cstdint>
#include <print>
#include <string>
#include <string_view>
#include <vector>

using Number = std::uint64_t;
using Powers = std::array<Number, 10>;

// The standard library has no integer power; std::pow works with floating-point numbers.
constexpr Number int_pow(Number base, int exponent) {
    Number result = 1;
    while (exponent-- > 0) result *= base;
    return result;
}

constexpr Powers powers(int exponent) {
    Powers power{};
    for (int d = 0; d < 10; d++) power[d] = int_pow(d, exponent);
    return power;
}

// Tests every number; takes the digits off with division and looks their powers up in a table.
std::vector<Number> by_division(int max_len) {
    std::vector<Number> found;
    for (int length = 1; length <= max_len; length++) {
        const Powers power = powers(length);
        const Number end = int_pow(10, length);
        for (Number n = length == 1 ? 0 : end / 10; n < end; n++) {
            Number total = 0;
            for (Number rest = n; rest > 0; rest /= 10) total += power[rest % 10];
            if (total == n) found.push_back(n);
        }
    }
    return found;
}

// Tests every number; reads the digits from its text and computes each power again.
std::vector<Number> by_text(int max_len) {
    std::vector<Number> found;
    const Number end = int_pow(10, max_len);
    for (Number n = 0; n < end; n++) {
        const std::string text = std::to_string(n);
        Number total = 0;
        for (char c : text) total += int_pow(c - '0', static_cast<int>(text.size()));
        if (total == n) found.push_back(n);
    }
    return found;
}

// The third method does not count digits in an array, as the Python version does, but in one 64-bit tally: four bits for
// each digit from 1 to 9 (enough for 15 places). Two combinations are then compared with one ==, and a table with the
// tallies of 0 to 999 handles three digits of a sum at a time. Zeros are not counted: the length of the sum settles them.
constexpr Number tally_digit(int digit) {
    return digit == 0 ? 0 : Number{1} << (4 * digit);
}

constexpr auto tally_of = [] {
    std::array<Number, 1000> table{};
    for (int n = 0; n < 1000; n++) table[n] = tally_digit(n / 100) + tally_digit(n / 10 % 10) + tally_digit(n % 10);
    return table;
}();

template <int length>
struct Search {
    static constexpr Powers power = powers(length);
    static constexpr Number low = length == 1 ? 0 : int_pow(10, length - 1);
    static constexpr Number high = int_pow(10, length);
    std::vector<Number>& found;

    // A sum is narcissistic when its own digits are the combination that made it.
    void check(Number total, Number tally) {
        if (total < low || total >= high) return;
        Number own = 0;
        for (Number rest = total; rest > 0; rest /= 1000) own += tally_of[rest % 1000];
        if (own == tally) found.push_back(total);
    }

    // Adds `places` more digits, none larger than `digit`. Because `places` is a template parameter, the compiler turns the
    // recursion into nested loops, one for each place.
    template <int places>
    void extend(int digit, Number total, Number tally) {
        for (int d = digit; d >= 0; d--) {
            if constexpr (places == 1) {
                check(total + power[d], tally + tally_digit(d));
            } else {
                extend<places - 1>(d, total + power[d], tally + tally_digit(d));
            }
        }
    }
};

// Tries each combination of digits once, the shorter lengths first.
template <int max_len>
void search_lengths(std::vector<Number>& found) {
    if constexpr (max_len > 1) search_lengths<max_len - 1>(found);
    Search<max_len>{found}.template extend<max_len>(9, 0, 0);
}

template <int max_len>
std::vector<Number> by_combinations(int) {
    std::vector<Number> found;
    search_lengths<max_len>(found);
    std::ranges::sort(found);
    return found;
}

void report(std::string_view name, std::vector<Number> (*search)(int), int max_len) {
    const auto start = std::chrono::steady_clock::now();
    const std::vector<Number> found = search(max_len);
    const std::chrono::duration<double, std::milli> ms = std::chrono::steady_clock::now() - start;
    std::println("{}, up to {} digits: {} found", name, max_len, found.size());
    for (std::string_view separator = ""; Number n : found) {
        std::print("{}{}", separator, n);
        separator = " ";
    }
    std::println("");
    std::println(stderr, "{}, up to {} digits: {:.3f} ms", name, max_len, ms.count());
}

int main() {
    report("Every number, by division", by_division, 6);
    report("Every number, by text", by_text, 6);
    report("Each combination of digits", by_combinations<6>, 6);
    report("Each combination of digits", by_combinations<15>, 15);
}
