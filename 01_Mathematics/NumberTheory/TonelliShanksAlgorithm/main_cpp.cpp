// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC solution uses uint64_t, which overflows on the 50-digit test case. C++ has no standard big integer, so this
// file swaps in the minimal arithmetic the algorithm needs: a 192-bit unsigned number (6 x 32-bit limbs) with add,
// subtract, compare and divide by a small number, and the RC multiply_modulus as double-and-add (p is 167 bits, so
// every sum stays below 2^168). The RC test pairs and output format are replaced by main_py.py's.
#include <array>
#include <cstdint>
#include <iostream>
#include <string>
#include <vector>

constexpr int LIMBS = 6;
using Big = std::array<uint32_t, LIMBS>; // little-endian limbs

Big big_from(uint32_t v) {
    Big r{};
    r[0] = v;
    return r;
}

// x = x * m + a
void mul_small_add(Big &x, uint32_t m, uint32_t a) {
    uint64_t carry = a;
    for (auto &w : x) {
        uint64_t t = (uint64_t)w * m + carry;
        w = (uint32_t)t;
        carry = t >> 32;
    }
}

// x = x / m, returns the remainder
uint32_t divmod_small(Big &x, uint32_t m) {
    uint64_t rem = 0;
    for (int i = LIMBS - 1; i >= 0; i--) {
        uint64_t t = (rem << 32) | x[i];
        x[i] = (uint32_t)(t / m);
        rem = t % m;
    }
    return (uint32_t)rem;
}

bool is_zero(const Big &x) {
    for (auto w : x) if (w) return false;
    return true;
}

int cmp(const Big &a, const Big &b) {
    for (int i = LIMBS - 1; i >= 0; i--) {
        if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
    }
    return 0;
}

Big add(Big a, const Big &b) {
    uint64_t carry = 0;
    for (int i = 0; i < LIMBS; i++) {
        uint64_t t = (uint64_t)a[i] + b[i] + carry;
        a[i] = (uint32_t)t;
        carry = t >> 32;
    }
    return a;
}

Big sub(Big a, const Big &b) { // a >= b
    int64_t borrow = 0;
    for (int i = 0; i < LIMBS; i++) {
        int64_t t = (int64_t)a[i] - b[i] - borrow;
        borrow = t < 0;
        a[i] = (uint32_t)t;
    }
    return a;
}

Big addmod(const Big &a, const Big &b, const Big &n) { // a, b < n
    Big s = add(a, b);
    if (cmp(s, n) >= 0) s = sub(s, n);
    return s;
}

Big multiply_modulus(const Big &a, const Big &b, const Big &modulus) {
    Big result{};
    for (int i = LIMBS * 32 - 1; i >= 0; i--) {
        result = addmod(result, result, modulus);
        if ((b[i / 32] >> (i % 32)) & 1) result = addmod(result, a, modulus);
    }
    return result;
}

Big power_modulus(Big base, Big exponent, const Big &modulus) {
    Big result = big_from(1);
    while (!is_zero(exponent)) {
        if (exponent[0] & 1) {
            result = multiply_modulus(result, base, modulus);
        }
        base = multiply_modulus(base, base, modulus);
        divmod_small(exponent, 2);
    }
    return result;
}

struct Pair {
    std::string n;
    std::string p;
};

struct Solution {
    Big root1;
    Big root2;
    bool is_square;
};

Big legendre(const Big &a, const Big &p) {
    Big e = sub(p, big_from(1)); // (p - 1) / 2
    divmod_small(e, 2);
    return power_modulus(a, e, p);
}

Solution tonelli_shanks(const Big &n, const Big &p) {
    const Big one = big_from(1);
    const Big pm1 = sub(p, one);
    if (cmp(legendre(n, p), one) != 0) {
        return Solution{big_from(0), big_from(0), false};
    }

    // Factor out powers of 2 from p - 1
    Big q = pm1;
    uint64_t s = 0;
    while ((q[0] & 1) == 0) {
        divmod_small(q, 2);
        s += 1;
    }

    if (s == 1) {
        Big e = add(p, one); // (p + 1) / 4
        divmod_small(e, 4);
        Big result = power_modulus(n, e, p);
        return Solution{result, sub(p, result), true};
    }

    // Find a non-square z such as ( z | p ) = -1
    Big z = big_from(2);
    while (cmp(legendre(z, p), pm1) != 0) {
        z = add(z, one);
    }

    Big c = power_modulus(z, q, p);
    Big t = power_modulus(n, q, p);
    uint64_t m = s;
    Big e = add(q, one); // (q + 1) / 2
    divmod_small(e, 2);
    Big result = power_modulus(n, e, p);

    while (cmp(t, one) != 0) {
        uint64_t i = 1;
        z = multiply_modulus(t, t, p);
        while (cmp(z, one) != 0 && i < m - 1) {
            i += 1;
            z = multiply_modulus(z, z, p);
        }
        Big b = c; // c ^ (2 ^ (m - i - 1)) by repeated squaring
        for (uint64_t k = m - i - 1; k > 0; k--) b = multiply_modulus(b, b, p);
        c = multiply_modulus(b, b, p);
        t = multiply_modulus(t, c, p);
        m = i;
        result = multiply_modulus(result, b, p);
    }
    return Solution{result, sub(p, result), true};
}

Big parse_dec(const std::string &s) {
    Big r{};
    for (char c : s) mul_small_add(r, 10, (uint32_t)(c - '0'));
    return r;
}

std::string to_dec(Big x) {
    std::string out;
    do { out.insert(out.begin(), (char)('0' + divmod_small(x, 10))); } while (!is_zero(x));
    return out;
}

int main() {
    const std::vector<Pair> tests = {
        {"10", "13"},
        {"56", "101"},
        {"1030", "10009"},
        {"44402", "100049"},
        {"665820697", "1000000009"},
        {"881398088036", "1000000000039"},
        {"41660815127637347468140745042827704103445750172002", "100000000000000000000000000000000000000000000000577"},
    };

    for (const Pair &test : tests) {
        Solution solution = tonelli_shanks(parse_dec(test.n), parse_dec(test.p));
        std::cout << "n = " << test.n << " p = " << test.p << "\n";
        if (solution.is_square) {
            std::cout << "\t  roots : " << to_dec(solution.root1) << " " << to_dec(solution.root2) << "\n";
        } else {
            std::cout << "\t  no solution exists\n";
        }
    }
}
