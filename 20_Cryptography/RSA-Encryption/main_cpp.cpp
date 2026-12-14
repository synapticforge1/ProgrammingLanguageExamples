// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C++ has no standard big integer, so this file holds the minimal arithmetic the task needs: a 192-bit unsigned
// number (6 x 32-bit limbs) with add, subtract, compare, multiply and divide by a small number, and modular
// multiplication by double-and-add (n is 143 bits, so every sum stays below 2^144).
#include <array>
#include <cstdint>
#include <format>
#include <iostream>
#include <string>

constexpr int LIMBS = 6;
using Big = std::array<uint32_t, LIMBS>; // little-endian limbs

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

Big mulmod(const Big &a, const Big &b, const Big &n) {
    Big r{};
    for (int i = LIMBS * 32 - 1; i >= 0; i--) {
        r = addmod(r, r, n);
        if ((b[i / 32] >> (i % 32)) & 1) r = addmod(r, a, n);
    }
    return r;
}

Big powmod(Big base, Big exp, const Big &n) {
    Big result{};
    result[0] = 1;
    while (!is_zero(exp)) {
        if (exp[0] & 1) result = mulmod(result, base, n);
        base = mulmod(base, base, n);
        divmod_small(exp, 2);
    }
    return result;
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

void show(const std::string &label, const std::string &value) {
    std::cout << std::format("{:<24} {}\n", label, value);
}

int main() {
    Big n = parse_dec("9516311845790656153499716760847001433441357"); // p*q = modulus
    Big e = parse_dec("65537");
    Big d = parse_dec("5617843187844953170308463622230283376298685");

    std::string message = "Rosetta Code!";
    show("message", message);

    std::string hex = "b'";
    Big pt{};
    for (unsigned char c : message) {
        hex += std::format("{:02x}", c);
        mul_small_add(pt, 256, c);
    }
    hex += "'";
    show("hex data", hex);

    show("plain text integer", to_dec(pt));
    if (cmp(pt, n) > 0) { std::cout << "plain text too large for key\n"; return 1; }

    Big ct = powmod(pt, e, n);
    show("encrypted text integer", to_dec(ct));

    Big dt = powmod(ct, d, n);
    show("decrypted text integer", to_dec(dt));

    std::string text;
    while (!is_zero(dt)) text.insert(text.begin(), (char)divmod_small(dt, 256));
    show("message", text);
}
