// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_py.py.
#include <stdint.h>
#include <stdio.h>

static uint64_t mod_pow(uint64_t base, uint64_t exp, uint64_t mod) {
    uint64_t res = 1;
    base %= mod;
    while (exp > 0) {
        if (exp & 1) res = (res * base) % mod;
        base = (base * base) % mod;
        exp >>= 1;
    }
    return res;
}

int main(void) {
    // Publicly shared prime (p) and generator (g)
    uint64_t p = 23, g = 5;

    // Alice's private key (a) and public key (A = g^a mod p)
    uint64_t a_private = 6;
    uint64_t a_public = mod_pow(g, a_private, p);

    // Bob's private key (b) and public key (B = g^b mod p)
    uint64_t b_private = 15;
    uint64_t b_public = mod_pow(g, b_private, p);

    // Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
    uint64_t alice_secret = mod_pow(b_public, a_private, p);
    uint64_t bob_secret = mod_pow(a_public, b_private, p);

    printf("Alice's Secret: %llu\n", (unsigned long long)alice_secret);
    printf("Bob's Secret: %llu\n", (unsigned long long)bob_secret);
    return 0;
}
