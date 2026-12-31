// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for the toolchain: it uses Boost.Multiprecision, which `zig run` does not have, so cpp_int is a small signed digit-array integer (base 10^9 limbs) with the operators Gospers needs. See ATTRIBUTION.md.
// The endless loop stops after the shared 1000 digits, printed 40 per line without the decimal point.
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <iostream>
#include <vector>

class cpp_int
{
    static constexpr int64_t BASE = 1000000000;
    std::vector<uint32_t> d;   // magnitude, little-endian, no leading zero limbs; empty is zero
    bool neg = false;

    void trim()
    {
        while (!d.empty() && d.back() == 0) d.pop_back();
        if (d.empty()) neg = false;
    }

    static int cmp_mag(const std::vector<uint32_t>& a, const std::vector<uint32_t>& b)
    {
        if (a.size() != b.size()) return a.size() < b.size() ? -1 : 1;
        for (size_t i = a.size(); i-- > 0;)
            if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
        return 0;
    }

    // a * m for one limb m
    static std::vector<uint32_t> mul_limb(const std::vector<uint32_t>& a, uint64_t m)
    {
        std::vector<uint32_t> r;
        uint64_t carry = 0;
        for (uint32_t x : a)
        {
            uint64_t cur = x * m + carry;
            r.push_back(uint32_t(cur % BASE));
            carry = cur / BASE;
        }
        if (carry) r.push_back(uint32_t(carry));
        while (!r.empty() && r.back() == 0) r.pop_back();
        return r;
    }

    // a - b for a >= b
    static std::vector<uint32_t> sub_mag(std::vector<uint32_t> a, const std::vector<uint32_t>& b)
    {
        int64_t borrow = 0;
        for (size_t i = 0; i < a.size(); i++)
        {
            int64_t cur = int64_t(a[i]) - (i < b.size() ? b[i] : 0) - borrow;
            borrow = cur < 0;
            a[i] = uint32_t(borrow ? cur + BASE : cur);
        }
        while (!a.empty() && a.back() == 0) a.pop_back();
        return a;
    }

public:
    cpp_int(int64_t v = 0) : neg(v < 0)
    {
        for (uint64_t u = neg ? -uint64_t(v) : uint64_t(v); u; u /= BASE) d.push_back(uint32_t(u % BASE));
    }

    explicit operator int() const
    {
        int64_t v = 0;
        for (size_t i = d.size(); i-- > 0;) v = v * BASE + d[i];
        return int(neg ? -v : v);
    }

    cpp_int operator-() const
    {
        cpp_int r = *this;
        if (!r.d.empty()) r.neg = !r.neg;
        return r;
    }

    friend cpp_int operator+(const cpp_int& a, const cpp_int& b)
    {
        cpp_int r;
        if (a.neg != b.neg)
        {
            bool a_larger = cmp_mag(a.d, b.d) >= 0;
            r.d = a_larger ? sub_mag(a.d, b.d) : sub_mag(b.d, a.d);
            r.neg = a_larger ? a.neg : b.neg;
            r.trim();
            return r;
        }
        int64_t carry = 0;
        for (size_t i = 0; i < std::max(a.d.size(), b.d.size()) || carry; i++)
        {
            int64_t cur = carry + (i < a.d.size() ? a.d[i] : 0) + (i < b.d.size() ? b.d[i] : 0);
            r.d.push_back(uint32_t(cur % BASE));
            carry = cur / BASE;
        }
        r.neg = a.neg;
        return r;
    }

    friend cpp_int operator-(const cpp_int& a, const cpp_int& b) { return a + -b; }

    friend cpp_int operator*(const cpp_int& a, const cpp_int& b)
    {
        cpp_int r;
        r.d.assign(a.d.size() + b.d.size(), 0);
        for (size_t i = 0; i < a.d.size(); i++)
        {
            uint64_t carry = 0;
            for (size_t j = 0; j < b.d.size(); j++)
            {
                uint64_t cur = r.d[i + j] + uint64_t(a.d[i]) * b.d[j] + carry;
                r.d[i + j] = uint32_t(cur % BASE);
                carry = cur / BASE;
            }
            r.d[i + b.d.size()] = uint32_t(carry);
        }
        r.neg = a.neg != b.neg;
        r.trim();
        return r;
    }

    // rounds toward zero; long division, each quotient limb found by bisection
    friend cpp_int operator/(const cpp_int& a, const cpp_int& b)
    {
        cpp_int r;
        std::vector<uint32_t> rem;
        r.d.assign(a.d.size(), 0);
        for (size_t i = a.d.size(); i-- > 0;)
        {
            if (!rem.empty() || a.d[i]) rem.insert(rem.begin(), a.d[i]);
            if (cmp_mag(rem, b.d) < 0) continue;
            int64_t lo = 1, hi = BASE - 1;
            while (lo < hi)
            {
                int64_t mid = (lo + hi + 1) / 2;
                if (cmp_mag(mul_limb(b.d, uint64_t(mid)), rem) <= 0) lo = mid;
                else hi = mid - 1;
            }
            r.d[i] = uint32_t(lo);
            rem = sub_mag(rem, mul_limb(b.d, uint64_t(lo)));
        }
        r.neg = a.neg != b.neg;
        r.trim();
        return r;
    }

    friend bool operator==(const cpp_int& a, const cpp_int& b) = default;

    cpp_int& operator++() { return *this = *this + 1; }
    cpp_int operator++(int) { cpp_int old = *this; ++*this; return old; }
};

class Gospers
{
    cpp_int q, r, t, i, n;

public:

    // use Gibbons spigot algorith based on the Gospers series
    Gospers() : q{1}, r{0}, t{1}, i{1}
    {
        ++*this; // move to the first digit
    }

    // the ++ prefix operator will move to the next digit
    Gospers& operator++()
    {
        n = (q*(27*i-12)+5*r) / (5*t);

        while(n != (q*(675*i-216)+125*r)/(125*t))
        {
            r = 3*(3*i+1)*(3*i+2)*((5*i-2)*q+r);
            q = i*(2*i-1)*q;
            t = 3*(3*i+1)*(3*i+2)*t;
            i++;

            n = (q*(27*i-12)+5*r) / (5*t);
        }

        q = 10*q;
        r = 10*r-10*n*t;

        return *this;
    }

    // the dereference operator will give the current digit
    int operator*()
    {
        return (int)n;
    }
};

int main()
{
    Gospers g;

    std::cout << *g;  // print the first digit

    for(int count = 2; count <= 1000; count++) // the shared data is the first 1000 digits
    {
        std::cout << *++g;  // increment to the next digit and print
        if (count % 40 == 0) std::cout << '\n';
    }
}
