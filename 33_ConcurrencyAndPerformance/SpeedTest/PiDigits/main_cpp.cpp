// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
#include <cfloat> // gmpxx.h needs it, but does not include it
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <format>
#include <gmpxx.h>
#include <numeric>
#include <print>
#include <string>
#include <string_view>
#include <vector>

constexpr std::uint64_t BILLION = 1'000'000'000;

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
std::string one_digit_at_a_time(int n) {
    const int passes = n + 10, places = passes * 10 / 3 + 10;
    std::vector<int> rest(places, 2);
    std::string digits;
    for (int done = 0; done < passes; done++) {
        int carry = 0;
        for (int i = places - 1; i > 0; i--) {
            const int number = rest[i] * 10 + carry;
            rest[i] = number % (2 * i + 1);
            carry = number / (2 * i + 1) * i;
        }
        const int number = rest[0] * 10 + carry;
        int digit = number / 10;
        rest[0] = number % 10;
        // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if (digit == 10) {
            digit = 0;
            auto last = digits.rbegin();
            while (*last == '9') *last++ = '0';
            ++*last;
        }
        digits += static_cast<char>('0' + digit);
    }
    return digits.substr(0, n);
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
std::string nine_digits_at_a_time(int n) {
    const int passes = (n + 7) / 9 + 1;
    std::vector<std::uint32_t> rest(passes * 30 + 10, 2);
    std::vector<std::uint64_t> groups;
    for (int done = 0; done < passes; done++) {
        std::uint64_t carry = 0;
        for (std::uint64_t i = (passes - done) * 30 + 9; i > 0; i--) {
            const std::uint64_t number = rest[i] * BILLION + carry;
            const std::uint64_t whole = number / (2 * i + 1);
            rest[i] = static_cast<std::uint32_t>(number - whole * (2 * i + 1));
            carry = whole * i;
        }
        if (done == 0) {
            carry += 2 * BILLION; // the first group is 3141592653
        } else if (carry >= BILLION) {
            carry -= BILLION;
            auto last = groups.rbegin();
            while (*last == BILLION - 1) *last++ = 0;
            ++*last;
        }
        groups.push_back(carry);
    }
    std::string digits;
    for (const std::uint64_t group : groups) std::format_to(std::back_inserter(digits), "{:09}", group);
    return digits.substr(0, n);
}

// mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
void set(mpz_class &number, std::uint64_t value) { mpz_import(number.get_mpz_t(), 1, -1, sizeof value, 0, 0, &value); }

struct Sum {
    mpz_class p = 1, q = 1, t = 0;
};

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
Sum add_terms(int a, int b) {
    Sum sum;
    if (b - a <= 32) {
        mpz_class factor;
        for (std::uint64_t k = a; k < static_cast<std::uint64_t>(b); k++) {
            if (k > 0) {
                set(factor, (6 * k - 5) * (2 * k - 1) * (6 * k - 1));
                sum.p *= factor;
                for (const std::uint64_t value : {k * k * k, std::uint64_t{10939058860032000}}) {
                    set(factor, value);
                    sum.q *= factor;
                    sum.t *= factor;
                }
            }
            set(factor, 545140134 * k + 13591409);
            if (k % 2) sum.t -= sum.p * factor;
            else sum.t += sum.p * factor;
        }
        return sum;
    }
    const int middle = std::midpoint(a, b);
    sum = add_terms(a, middle);
    const Sum right = add_terms(middle, b);
    sum.t *= right.q;
    sum.t += sum.p * right.t;
    sum.p *= right.p;
    sum.q *= right.q;
    return sum;
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
std::string all_at_once(int n) {
    Sum sum = add_terms(0, n / 14 + 2);
    mpz_class root;
    mpz_ui_pow_ui(root.get_mpz_t(), 10, 2 * n + 10);
    root *= 10005;
    root = sqrt(root); // has 6 digits more than needed
    sum.q *= root;
    sum.q *= 426880;
    sum.t *= 1000000;
    sum.q /= sum.t;
    return sum.q.get_str();
}

void report(std::string_view name, int n, std::string (*pi_digits)(int)) {
    const auto start = std::chrono::steady_clock::now();
    const std::string digits = pi_digits(n);
    const std::chrono::duration<double, std::milli> ms = std::chrono::steady_clock::now() - start;
    int sum = 0;
    for (const char digit : digits) sum += digit - '0';
    std::println("{}, {} digits: ends in {}, sum of the digits = {}", name, n, digits.substr(n - 10), sum);
    std::println(stderr, "{}, {} digits: {:.3f} ms", name, n, ms.count());
}

int main() {
    report("One digit at a time", 1000, one_digit_at_a_time);
    report("Nine digits at a time", 1000, nine_digits_at_a_time);
    report("All at once", 1000, all_at_once);
    report("All at once", 10000, all_at_once);
}
