// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data: RC's boost::multiprecision cpp_int is not available under `zig run`, so a small 256-bit unsigned integer (eight 32-bit limbs; 7^73 needs 205 bits) with the operators isqrt uses stands in, and the tables are main_py.py's. See ATTRIBUTION.md.
#include <array>
#include <cstdint>
#include <iomanip>
#include <iostream>
#include <string>

struct Big {
    std::array<uint32_t, 8> w{};   // little-endian 32-bit limbs
    Big(uint32_t v = 0) { w[0] = v; }

    bool operator<=(const Big& b) const {
        for (int i = 7; i >= 0; i--)
            if (w[i] != b.w[i]) return w[i] < b.w[i];
        return true;
    }
    bool operator>(const Big& b) const { return !(*this <= b); }
    bool operator>=(const Big& b) const { return b <= *this; }
    bool is_zero() const {
        for (auto limb : w) if (limb) return false;
        return true;
    }
    Big& operator<<=(int k) {   // 0 < k < 32
        uint32_t carry = 0;
        for (int i = 0; i < 8; i++) {
            uint32_t next = w[i] >> (32 - k);
            w[i] = (w[i] << k) | carry;
            carry = next;
        }
        return *this;
    }
    Big& operator>>=(int k) {   // 0 < k < 32
        for (int i = 0; i < 8; i++) {
            uint32_t hi = i + 1 < 8 ? w[i + 1] : 0;
            w[i] = (w[i] >> k) | (hi << (32 - k));
        }
        return *this;
    }
    Big& operator+=(const Big& b) {
        uint64_t carry = 0;
        for (int i = 0; i < 8; i++) {
            uint64_t s = (uint64_t)w[i] + b.w[i] + carry;
            w[i] = (uint32_t)s;
            carry = s >> 32;
        }
        return *this;
    }
    Big& operator-=(const Big& b) {   // for *this >= b
        int64_t borrow = 0;
        for (int i = 0; i < 8; i++) {
            int64_t d = (int64_t)w[i] - b.w[i] - borrow;
            borrow = d < 0;
            w[i] = (uint32_t)(d + (borrow ? 4294967296LL : 0));
        }
        return *this;
    }
    Big& operator*=(uint32_t m) {
        uint64_t carry = 0;
        for (int i = 0; i < 8; i++) {
            uint64_t p = (uint64_t)w[i] * m + carry;
            w[i] = (uint32_t)p;
            carry = p >> 32;
        }
        return *this;
    }
    uint32_t divmod(uint32_t d) {   // divides in place, returns the remainder
        uint64_t rem = 0;
        for (int i = 7; i >= 0; i--) {
            uint64_t cur = (rem << 32) | w[i];
            w[i] = (uint32_t)(cur / d);
            rem = cur % d;
        }
        return (uint32_t)rem;
    }
};

Big operator+(Big a, const Big& b) { return a += b; }
Big operator-(Big a, const Big& b) { return a -= b; }

Big isqrt(Big x) {
    Big q = 1;
    while (q <= x)
        q <<= 2;
    Big r = 0;
    while (q > 1) {
        q >>= 2;
        Big s = r + q;          // t = x - r - q
        bool ok = x >= s;       // t >= 0
        r >>= 1;
        if (ok) {
            x -= s;
            r += q;
        }
    }
    return r;
}

std::string commatize(Big n) {
    std::string digits;
    do {
        digits.insert(digits.begin(), (char)('0' + n.divmod(10)));
    } while (!n.is_zero());
    std::string result;
    for (size_t i = 0; i < digits.size(); ++i) {
        if (i > 0 && (digits.size() - i) % 3 == 0)
            result += ',';
        result += digits[i];
    }
    return result;
}

int main() {
    std::cout << "The integer square root of integers from 0 to 65 are:\n";
    for (int n = 0; n <= 65; ++n)
        std::cout << isqrt(Big(n)).w[0] << ' ';
    std::cout << "\n";

    std::cout << "\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:\n";
    std::cout << "power                                    7 ^ power                                                 integer square root\n";
    std::cout << "----- --------------------------------------------------------------------------------- -----------------------------------------\n";
    Big p = 7;
    for (int n = 1; n <= 73; n += 2, p *= 49) {
        std::cout << std::setw(2) << n << ' '
            << std::setw(84) << commatize(p) << "   "
            << std::setw(41) << commatize(isqrt(p))
            << '\n';
    }
    return 0;
}
