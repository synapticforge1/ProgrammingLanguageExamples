// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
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

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
constexpr int parts = 4, part_digits = 15, max_digits = parts * part_digits;
constexpr Number part_limit = int_pow(10, part_digits);

// What one of each digit in a part is worth: 10^14 to 1.
constexpr auto unit = [] {
    std::array<Number, part_digits> table{};
    for (int i = 0; i < part_digits; i++) table[i] = int_pow(10, part_digits - 1 - i);
    return table;
}();

struct Sum {
    std::array<Number, parts> part{};

    // This sum + times * power.
    Sum plus(const Sum& power, int times) const {
        Sum result;
        Number carry = 0;
        for (int i = parts - 1; i >= 0; i--) {
            const Number value = part[i] + power.part[i] * times + carry;
            carry = value / part_limit;
            result.part[i] = value % part_limit;
        }
        return result;
    }

    int digit_at(int place) const { return static_cast<int>(part[place / part_digits] / unit[place % part_digits] % 10); }
};

class Fitting {
    using Counts = std::array<std::int8_t, 10>;
    std::array<Sum, 10> power;
    Counts count{};
    int length = 0;
    std::vector<std::string> found;  // with zeros in front, so that sorting texts sorts numbers

    // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
    // how often each digit is among them, and `small` how many of them are `digit` or less.
    void fill(int digit, int places, const Sum& total, int fixed, Counts seen, int small) {
        const Sum top = total.plus(power[digit], places);
        const int first = max_digits - length;  // the place of the first digit; those before it must stay 0
        for (; fixed < max_digits; fixed++) {
            const int d = total.digit_at(fixed);
            if (d != top.digit_at(fixed)) break;
            if (fixed < first) {
                if (d != 0) return;
                continue;
            }
            if (d == 0 && fixed == first && length > 1) return;
            seen[d]++;
            if (d > digit ? seen[d] > count[d] : ++small > places) return;
        }
        if (fixed == max_digits) {  // the limits are equal, and every digit fits
            std::string& text = found.emplace_back();
            for (int i = 0; i < max_digits; i++) text += static_cast<char>('0' + total.digit_at(i));
            return;
        }
        small -= seen[digit];
        for (int times = seen[digit]; times <= places - small; times++) {
            count[digit] = static_cast<std::int8_t>(times);
            fill(digit - 1, places - times, total.plus(power[digit], times), fixed, seen, small);
        }
    }

public:
    std::vector<std::string> search(int max_len) {
        for (Sum& p : power) p.part.back() = 1;
        for (length = 1; length <= max_len; length++) {
            for (int d = 0; d < 10; d++) power[d] = Sum{}.plus(power[d], d);
            fill(9, length, Sum{}, 0, Counts{}, 0);
        }
        std::ranges::sort(found);
        for (std::string& text : found) text.erase(0, std::min(text.find_first_not_of('0'), text.size() - 1));
        return found;
    }
};

std::vector<std::string> by_fitting(int max_len) {
    return Fitting{}.search(max_len);
}

template <typename Found>
void report(std::string_view name, std::vector<Found> (*search)(int), int max_len) {
    const auto start = std::chrono::steady_clock::now();
    const std::vector<Found> found = search(max_len);
    const std::chrono::duration<double, std::milli> ms = std::chrono::steady_clock::now() - start;
    std::println("{}, up to {} digits: {} found", name, max_len, found.size());
    for (std::string_view separator = ""; const Found& n : found) {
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
    report("Combinations that still fit", by_fitting, 15);
    report("Combinations that still fit", by_fitting, 60);
}
