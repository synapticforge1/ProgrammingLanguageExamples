// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC solution uses uint64_t, which overflows on the 50-digit test case. C has no big integers here, so this file
// adds the minimal arithmetic ts() needs: a 192-bit unsigned number (6 x 32-bit limbs) with add, subtract, compare and
// divide by a small number, and modular multiplication by double-and-add (p is 167 bits, so every sum stays below 2^168).
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define LIMBS 6
typedef struct { uint32_t w[LIMBS]; } Big; // little-endian limbs

static Big big_from(uint32_t v) { Big r; memset(&r, 0, sizeof r); r.w[0] = v; return r; }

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

static bool is_zero(const Big *x) {
    for (int i = 0; i < LIMBS; i++) if (x->w[i]) return false;
    return true;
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
    Big r = big_from(0);
    for (int i = LIMBS * 32 - 1; i >= 0; i--) {
        r = addmod(r, r, n);
        if ((b.w[i / 32] >> (i % 32)) & 1) r = addmod(r, a, n);
    }
    return r;
}

// the RC modpow, over Big
static Big modpow(Big a, Big b, const Big *n) {
    Big x = big_from(1), y = a;
    while (!is_zero(&b)) {
        if (b.w[0] & 1) x = mulmod(x, y, n);
        y = mulmod(y, y, n);
        divmod_small(&b, 2);
    }
    return x;
}

struct Solution {
    Big root1, root2;
    bool exists;
};

struct Solution makeSolution(Big root1, Big root2, bool exists) {
    struct Solution sol;
    sol.root1 = root1;
    sol.root2 = root2;
    sol.exists = exists;
    return sol;
}

struct Solution ts(Big n, Big p) {
    Big one = big_from(1);
    Big pm1 = sub(p, one);
    Big half = pm1; // (p - 1) / 2
    divmod_small(&half, 2);
    Big q = pm1;
    uint64_t ss = 0;
    Big z = big_from(2);
    Big c, r, t;
    uint64_t m;

    Big leg = modpow(n, half, &p);

    if (cmp(&leg, &one) != 0) {
        return makeSolution(big_from(0), big_from(0), false);
    }

    while ((q.w[0] & 1) == 0) {
        ss += 1;
        divmod_small(&q, 2);
    }

    if (ss == 1) {
        Big e = add(p, one); // (p + 1) / 4
        divmod_small(&e, 4);
        Big r1 = modpow(n, e, &p);
        return makeSolution(r1, sub(p, r1), true);
    }

    for (;;) {
        Big lz = modpow(z, half, &p);
        if (cmp(&lz, &pm1) == 0) break;
        z = add(z, one);
    }

    c = modpow(z, q, &p);
    Big e = add(q, one); // (q + 1) / 2
    divmod_small(&e, 2);
    r = modpow(n, e, &p);
    t = modpow(n, q, &p);
    m = ss;

    while (true) {
        uint64_t i = 0;
        Big zz = t;
        Big b = c;
        uint64_t k;
        if (cmp(&t, &one) == 0) {
            return makeSolution(r, sub(p, r), true);
        }
        while (cmp(&zz, &one) != 0 && i < (m - 1)) {
            zz = mulmod(zz, zz, &p);
            i++;
        }
        k = m - i - 1;
        while (k > 0) {
            b = mulmod(b, b, &p);
            k--;
        }
        r = mulmod(r, b, &p);
        c = mulmod(b, b, &p);
        t = mulmod(t, c, &p);
        m = i;
    }
}

static Big parse_dec(const char *s) {
    Big r = big_from(0);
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

void test(const char *ns, const char *ps) {
    Big n = parse_dec(ns), p = parse_dec(ps);
    struct Solution sol = ts(n, p);
    char a[64], b[64];
    printf("n = %s p = %s\n", ns, ps);
    if (sol.exists) {
        to_dec(sol.root1, a);
        to_dec(sol.root2, b);
        printf("\t  roots : %s %s\n", a, b);
    } else {
        printf("\t  no solution exists\n");
    }
}

int main() {
    test("10", "13");
    test("56", "101");
    test("1030", "10009");
    test("44402", "100049");
    test("665820697", "1000000009");
    test("881398088036", "1000000000039");
    test("41660815127637347468140745042827704103445750172002", "100000000000000000000000000000000000000000000000577");

    return 0;
}
