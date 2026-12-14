// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_py.py.
#include <cstdint>
#include <iostream>

static std::uint64_t mod_pow(std::uint64_t base, std::uint64_t exp, std::uint64_t mod) {
    std::uint64_t res = 1;
    base %= mod;
    while (exp > 0) {
        if (exp & 1) res = (res * base) % mod;
        base = (base * base) % mod;
        exp >>= 1;
    }
    return res;
}

int main() {
    // Publicly shared prime (p) and generator (g)
    const std::uint64_t p = 23, g = 5;

    // Alice's private key (a) and public key (A = g^a mod p)
    const std::uint64_t a_private = 6;
    const std::uint64_t a_public = mod_pow(g, a_private, p);

    // Bob's private key (b) and public key (B = g^b mod p)
    const std::uint64_t b_private = 15;
    const std::uint64_t b_public = mod_pow(g, b_private, p);

    // Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
    const std::uint64_t alice_secret = mod_pow(b_public, a_private, p);
    const std::uint64_t bob_secret = mod_pow(a_public, b_private, p);

    std::cout << "Alice's Secret: " << alice_secret << "\n";
    std::cout << "Bob's Secret: " << bob_secret << "\n";
    return 0;
}
