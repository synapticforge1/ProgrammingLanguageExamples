// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC solution uses GMP (mpz_powm). C has no big integers here, so this file holds the minimal arithmetic the
// task needs: a 192-bit unsigned number (6 x 32-bit limbs) with add, subtract, compare, multiply and divide by a small
// number, and modular multiplication by double-and-add (n is 143 bits, so every sum stays below 2^144).
#include <stdio.h>
#include <stdint.h>
#include <string.h>

#define LIMBS 6
typedef struct { uint32_t w[LIMBS]; } Big; // little-endian limbs

static Big big_zero(void) { Big r; memset(&r, 0, sizeof r); return r; }

// x = x * m + a
static void mul_small_add(Big *x, uint32_t m, uint32_t a) {
    uint64_t carry = a;
    for (int i = 0; i < LIMBS; i++) {
        uint64_t t = (uint64_t)x->w[i] * m + carry;
        x->w[i] = (uint32_t)t;
        carry = t >> 32;
    }
}

// x = x / m, returns the remainder
static uint32_t divmod_small(Big *x, uint32_t m) {
    uint64_t rem = 0;
    for (int i = LIMBS - 1; i >= 0; i--) {
        uint64_t t = (rem << 32) | x->w[i];
        x->w[i] = (uint32_t)(t / m);
        rem = t % m;
    }
    return (uint32_t)rem;
}

static int is_zero(const Big *x) {
    for (int i = 0; i < LIMBS; i++) if (x->w[i]) return 0;
    return 1;
}

static int cmp(const Big *a, const Big *b) {
    for (int i = LIMBS - 1; i >= 0; i--) {
        if (a->w[i] != b->w[i]) return a->w[i] < b->w[i] ? -1 : 1;
    }
    return 0;
}

static Big add(Big a, Big b) {
    uint64_t carry = 0;
    for (int i = 0; i < LIMBS; i++) {
        uint64_t t = (uint64_t)a.w[i] + b.w[i] + carry;
        a.w[i] = (uint32_t)t;
        carry = t >> 32;
    }
    return a;
}

static Big sub(Big a, Big b) { // a >= b
    int64_t borrow = 0;
    for (int i = 0; i < LIMBS; i++) {
        int64_t t = (int64_t)a.w[i] - b.w[i] - borrow;
        borrow = t < 0;
        a.w[i] = (uint32_t)t;
    }
    return a;
}

static Big addmod(Big a, Big b, const Big *n) { // a, b < n
    Big s = add(a, b);
    if (cmp(&s, n) >= 0) s = sub(s, *n);
    return s;
}

static Big mulmod(Big a, Big b, const Big *n) {
    Big r = big_zero();
    for (int i = LIMBS * 32 - 1; i >= 0; i--) {
        r = addmod(r, r, n);
        if ((b.w[i / 32] >> (i % 32)) & 1) r = addmod(r, a, n);
    }
    return r;
}

static Big powmod(Big base, Big exp, const Big *n) {
    Big result = big_zero();
    result.w[0] = 1;
    while (!is_zero(&exp)) {
        if (exp.w[0] & 1) result = mulmod(result, base, n);
        base = mulmod(base, base, n);
        divmod_small(&exp, 2);
    }
    return result;
}

static Big parse_dec(const char *s) {
    Big r = big_zero();
    for (; *s; s++) mul_small_add(&r, 10, (uint32_t)(*s - '0'));
    return r;
}

static void to_dec(Big x, char *out) {
    char tmp[64];
    int len = 0;
    do { tmp[len++] = (char)('0' + divmod_small(&x, 10)); } while (!is_zero(&x));
    for (int i = 0; i < len; i++) out[i] = tmp[len - 1 - i];
    out[len] = 0;
}

static void show(const char *label, const char *value) { printf("%-24s %s\n", label, value); }

int main(void) {
    Big n = parse_dec("9516311845790656153499716760847001433441357"); // p*q = modulus
    Big e = parse_dec("65537");
    Big d = parse_dec("5617843187844953170308463622230283376298685");
    char buf[64];

    const char *message = "Rosetta Code!";
    show("message", message);

    char hex[64] = "b'";
    Big pt = big_zero();
    for (const char *p = message; *p; p++) {
        char h[3];
        snprintf(h, sizeof h, "%02x", (unsigned char)*p);
        strcat(hex, h);
        mul_small_add(&pt, 256, (unsigned char)*p);
    }
    strcat(hex, "'");
    show("hex data", hex);

    to_dec(pt, buf);
    show("plain text integer", buf);
    if (cmp(&pt, &n) > 0) { puts("plain text too large for key"); return 1; }

    Big ct = powmod(pt, e, &n);
    to_dec(ct, buf);
    show("encrypted text integer", buf);

    Big dt = powmod(ct, d, &n);
    to_dec(dt, buf);
    show("decrypted text integer", buf);

    char text[32];
    int len = 0;
    while (!is_zero(&dt)) text[len++] = (char)divmod_small(&dt, 256);
    for (int i = 0; i < len / 2; i++) { char t = text[i]; text[i] = text[len - 1 - i]; text[len - 1 - i] = t; }
    text[len] = 0;
    show("message", text);
    return 0;
}
