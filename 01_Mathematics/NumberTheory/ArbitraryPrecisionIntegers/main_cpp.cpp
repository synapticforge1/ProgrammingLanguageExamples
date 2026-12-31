// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for the toolchain: it uses Boost.Multiprecision's GMP backend, which `zig run` does not have, so the power is computed with a small digit-array integer (base 10^9 limbs, 5^(4^(3^2)) by squaring). See ATTRIBUTION.md.
#include <cstdint>
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>

// little-endian base-10^9 limbs
using Big = std::vector<uint32_t>;
constexpr uint32_t BASE = 1000000000u;

Big square(const Big &a) {
    Big r(a.size() * 2, 0);
    for (size_t i = 0; i < a.size(); i++) {
        uint64_t carry = 0;
        for (size_t j = 0; j < a.size(); j++) {
            uint64_t cur = r[i + j] + (uint64_t)a[i] * a[j] + carry;
            r[i + j] = (uint32_t)(cur % BASE);
            carry = cur / BASE;
        }
        r[i + a.size()] = (uint32_t)carry;
    }
    while (r.size() > 1 && r.back() == 0) r.pop_back();
    return r;
}

// a ** (2 ** k) for a small base
Big pow_of_two_exponent(uint32_t base, int k) {
    Big r{base};
    for (int i = 0; i < k; i++) r = square(r);
    return r;
}

std::string to_string(const Big &a) {
    std::string s = std::to_string(a.back());
    char buf[16];
    for (size_t i = a.size() - 1; i-- > 0;) {
        std::snprintf(buf, sizeof buf, "%09u", a[i]);
        s += buf;
    }
    return s;
}

int main() {
    // 4**3**2 == 2**18, so 5**4**3**2 is 18 squarings of 5
    std::string s = to_string(pow_of_two_exponent(5, 18));
    std::cout << "5**4**3**2 = " << s.substr(0, 20) << "..." << s.substr(s.length() - 20, 20)
              << " and has " << s.length() << " digits" << std::endl;
    return 0;
}
