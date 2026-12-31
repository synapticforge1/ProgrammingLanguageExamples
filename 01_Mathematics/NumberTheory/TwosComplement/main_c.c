// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Based on the Rosetta Code C solution (GFDL 1.3: a = -a), adapted to the shared test data (32-bit patterns of ~n + 1 for seven values). See ATTRIBUTION.md.
#include <stdint.h>
#include <stdio.h>

static void bits32(uint32_t x, char *out) {
    for (int i = 0; i < 32; i++) out[i] = ((x >> (31 - i)) & 1u) ? '1' : '0';
    out[32] = '\0';
}

int main(void) {
    int32_t values[] = {0, 1, -1, 42, -42, 2147483647, INT32_MIN};
    for (int i = 0; i < 7; i++) {
        uint32_t b = (uint32_t)values[i];
        uint32_t flipped = ~b;
        uint32_t plus_one = flipped + 1u;
        if (plus_one != 0u - b) return 1; // the RC solution: a = -a gives the same bits (unsigned, so no overflow)
        char s1[33], s2[33], s3[33];
        bits32(b, s1);
        bits32(flipped, s2);
        bits32(plus_one, s3);
        printf("n=%d bits=%s flipped=%s plus_one=%s result=%d\n", values[i], s1, s2, s3, (int32_t)plus_one);
    }
    return 0;
}
