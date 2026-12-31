// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the RC code used double (17 digits); the shared output has 50 decimals, so the fraction is held exactly as P/Q in a small
// big-number type (128 limbs of 9 decimal digits): the RC backward loop temp = b / (a + temp) becomes P, Q = b*Q, a*Q + P, and the
// 50 digits come from long division by repeated subtraction, rounded half to even.
#include <array>
#include <cstdint>
#include <functional>
#include <iostream>
#include <string>
#include <utility>

constexpr int N = 128;
constexpr int64_t BASE = 1000000000LL;
using Big = std::array<int64_t, N>;

Big from_int(int64_t v) { Big r{}; r[0] = v; return r; }

Big mul_small(const Big &x, int64_t k) {
    Big r{}; int64_t c = 0;
    for (int i = 0; i < N; i++) { int64_t v = x[i] * k + c; r[i] = v % BASE; c = v / BASE; }
    return r;
}

Big add(const Big &x, const Big &y) {
    Big r{}; int64_t c = 0;
    for (int i = 0; i < N; i++) { int64_t v = x[i] + y[i] + c; r[i] = v % BASE; c = v / BASE; }
    return r;
}

int cmp(const Big &x, const Big &y) {
    for (int i = N - 1; i >= 0; i--) if (x[i] != y[i]) return x[i] < y[i] ? -1 : 1;
    return 0;
}

void sub(Big &x, const Big &y) {
    int64_t borrow = 0;
    for (int i = 0; i < N; i++) {
        int64_t v = x[i] - y[i] - borrow;
        if (v < 0) { v += BASE; borrow = 1; } else borrow = 0;
        x[i] = v;
    }
}

std::string calc(const std::function<std::pair<int64_t, int64_t>(int)> &f, int n) {
    Big p = from_int(0), q = from_int(1);
    for (int ni = n; ni >= 1; ni--) {
        auto [a, b] = f(ni);
        Big np = mul_small(q, b);
        q = add(mul_small(q, a), p);
        p = np;
    }
    Big r = add(mul_small(q, f(0).first), p);
    int digits[51];
    for (int k = 0; k < 51; k++) {
        if (k > 0) r = mul_small(r, 10);
        int dg = 0;
        while (cmp(r, q) >= 0) { sub(r, q); dg++; }
        digits[k] = dg;
    }
    int c = cmp(mul_small(r, 2), q);
    if (c > 0 || (c == 0 && (digits[50] & 1))) {
        for (int k = 50; k >= 0; k--) {
            if (++digits[k] < 10) break;
            digits[k] = 0;
        }
    }
    std::string s = std::to_string(digits[0]) + ".";
    for (int k = 1; k < 51; k++) s += char('0' + digits[k]);
    return s;
}

int main() {
    std::function<std::pair<int64_t, int64_t>(int)> fs[3] = {
        [](int n) { return std::make_pair<int64_t, int64_t>(n > 0 ? 2 : 1, 1); },
        [](int n) { return std::make_pair<int64_t, int64_t>(n > 0 ? n : 2, n > 1 ? n - 1 : 1); },
        [](int n) { return std::make_pair<int64_t, int64_t>(n > 0 ? 6 : 3, (int64_t)(2 * n - 1) * (2 * n - 1)); },
    };
    const char *names[3] = {"sqrt(2) ~ ", "e       ~ ", "pi      ~ "};
    for (int i = 0; i < 3; i++) std::cout << names[i] << calc(fs[i], 200) << "\n";
    return 0;
}
