// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the toolchain: it uses GMP (mpz_pow_ui), which `zig run` does not have, so the power is computed with a small digit-array integer (base 10^9 limbs, 5^(2^18) by 18 squarings). See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define BASE 1000000000u

typedef struct { uint32_t *d; size_t n; } Big;   // little-endian base-10^9 limbs

static Big big_from(uint32_t v) {
    Big b; b.d = malloc(sizeof(uint32_t)); b.d[0] = v; b.n = 1; return b;
}

static Big big_square(Big a) {
    Big r; r.n = a.n * 2; r.d = calloc(r.n, sizeof(uint32_t));
    for (size_t i = 0; i < a.n; i++) {
        uint64_t carry = 0;
        for (size_t j = 0; j < a.n; j++) {
            uint64_t cur = r.d[i + j] + (uint64_t)a.d[i] * a.d[j] + carry;
            r.d[i + j] = (uint32_t)(cur % BASE);
            carry = cur / BASE;
        }
        r.d[i + a.n] = (uint32_t)carry;
    }
    while (r.n > 1 && r.d[r.n - 1] == 0) r.n--;
    free(a.d);
    return r;
}

static char *big_str(Big a, size_t *len) {
    char *s = malloc(a.n * 9 + 1), *p = s;
    p += sprintf(p, "%u", a.d[a.n - 1]);
    for (size_t i = a.n - 1; i-- > 0;) p += sprintf(p, "%09u", a.d[i]);
    *len = (size_t)(p - s);
    return s;
}

int main(void) {
    Big a = big_from(5);
    for (int i = 0; i < 18; i++) a = big_square(a);   // 5^(2^18) = 5^(4^(3^2))
    size_t len;
    char *s = big_str(a, &len);
    printf("5**4**3**2 = %.20s...%s and has %zu digits\n", s, s + len - 20, len);
    free(s);
    free(a.d);
    return 0;
}
