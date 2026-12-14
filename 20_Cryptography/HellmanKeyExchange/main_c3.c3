// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_c.c.
import std::io;

fn ulong mod_pow(ulong base, ulong exp, ulong mod)
{
    ulong res = 1;
    base %= mod;
    while (exp > 0)
    {
        if (exp & 1 == 1)
        {
            res = (res * base) % mod;
        }
        base = (base * base) % mod;
        exp >>= 1;
    }
    return res;
}

fn void main()
{
    // Publicly shared prime (p) and generator (g)
    ulong p = 23;
    ulong g = 5;

    // Alice's private key (a) and public key (A = g^a mod p)
    ulong a_private = 6;
    ulong a_public = mod_pow(g, a_private, p);

    // Bob's private key (b) and public key (B = g^b mod p)
    ulong b_private = 15;
    ulong b_public = mod_pow(g, b_private, p);

    // Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
    ulong alice_secret = mod_pow(b_public, a_private, p);
    ulong bob_secret = mod_pow(a_public, b_private, p);

    io::printfn("Alice's Secret: %d", alice_secret);
    io::printfn("Bob's Secret: %d", bob_secret);
}
