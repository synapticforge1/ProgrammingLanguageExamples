// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data: RC's isqrt uses int64_t, which stops at 7^21, so this one keeps its steps on a 256-bit unsigned integer (eight 32-bit limbs; 7^73 needs 205 bits) and prints main_py.py's tables. See ATTRIBUTION.md.
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define LIMBS 8

typedef struct { uint32_t w[LIMBS]; } Big;   // little-endian 32-bit limbs

static Big big_from(uint32_t v) {
    Big b;
    memset(&b, 0, sizeof b);
    b.w[0] = v;
    return b;
}

static int big_cmp(Big a, Big b) {
    for (int i = LIMBS - 1; i >= 0; i--) {
        if (a.w[i] != b.w[i]) return a.w[i] < b.w[i] ? -1 : 1;
    }
    return 0;
}

static Big big_add(Big a, Big b) {
    Big r;
    uint64_t carry = 0;
    for (int i = 0; i < LIMBS; i++) {
        uint64_t s = (uint64_t)a.w[i] + b.w[i] + carry;
        r.w[i] = (uint32_t)s;
        carry = s >> 32;
    }
    return r;
}

// a - b, for a >= b
static Big big_sub(Big a, Big b) {
    Big r;
    int64_t borrow = 0;
    for (int i = 0; i < LIMBS; i++) {
        int64_t d = (int64_t)a.w[i] - b.w[i] - borrow;
        borrow = d < 0;
        r.w[i] = (uint32_t)(d + (borrow ? 4294967296LL : 0));
    }
    return r;
}

static Big big_shl2(Big a) {
    Big r;
    uint32_t carry = 0;
    for (int i = 0; i < LIMBS; i++) {
        r.w[i] = (a.w[i] << 2) | carry;
        carry = a.w[i] >> 30;
    }
    return r;
}

static Big big_shr(Big a, int k) {   // 0 < k < 32
    Big r;
    for (int i = 0; i < LIMBS; i++) {
        uint32_t hi = i + 1 < LIMBS ? a.w[i + 1] : 0;
        r.w[i] = (a.w[i] >> k) | (hi << (32 - k));
    }
    return r;
}

static Big big_mul_small(Big a, uint32_t m) {
    Big r;
    uint64_t carry = 0;
    for (int i = 0; i < LIMBS; i++) {
        uint64_t p = (uint64_t)a.w[i] * m + carry;
        r.w[i] = (uint32_t)p;
        carry = p >> 32;
    }
    return r;
}

// divides a by d in place and returns the remainder
static uint32_t big_divmod_small(Big *a, uint32_t d) {
    uint64_t rem = 0;
    for (int i = LIMBS - 1; i >= 0; i--) {
        uint64_t cur = (rem << 32) | a->w[i];
        a->w[i] = (uint32_t)(cur / d);
        rem = cur % d;
    }
    return (uint32_t)rem;
}

static Big isqrt(Big x) {
    Big one = big_from(1);
    Big q = one;
    while (big_cmp(q, x) <= 0) {
        q = big_shl2(q);
    }
    Big z = x;
    Big r = big_from(0);
    while (big_cmp(q, one) > 0) {
        q = big_shr(q, 2);
        Big s = big_add(r, q);          // t = z - r - q
        int ok = big_cmp(z, s) >= 0;    // t >= 0
        r = big_shr(r, 1);
        if (ok) {
            z = big_sub(z, s);
            r = big_add(r, q);
        }
    }
    return r;
}

// decimal text of a, with commas, right-aligned in width columns
static void print_commas(Big a, int width) {
    char digits[100];
    int n = 0;
    do {
        digits[n++] = (char)('0' + big_divmod_small(&a, 10));
    } while (big_cmp(a, big_from(0)) != 0);
    char out[140];
    int len = 0;
    for (int i = n - 1; i >= 0; i--) {
        out[len++] = digits[i];
        if (i > 0 && i % 3 == 0) out[len++] = ',';
    }
    out[len] = 0;
    printf("%*s", width, out);
}

int main() {
    printf("The integer square root of integers from 0 to 65 are:\n");
    for (int n = 0; n <= 65; n++) {
        Big r = isqrt(big_from((uint32_t)n));
        printf("%u ", r.w[0]);
    }
    printf("\n");

    printf("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:\n");
    printf("power                                    7 ^ power                                                 integer square root\n");
    printf("----- --------------------------------------------------------------------------------- -----------------------------------------\n");
    Big p = big_from(7);
    for (int n = 1; n <= 73; n += 2) {
        printf("%2d ", n);
        print_commas(p, 84);
        printf("   ");
        print_commas(isqrt(p), 41);
        printf("\n");
        p = big_mul_small(p, 49);
    }
    return 0;
}
