// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_c.c.
import std.stdio : writefln;

ulong modPow(ulong base, ulong exp, ulong mod) {
    ulong res = 1;
    base %= mod;
    while (exp > 0) {
        if (exp % 2 == 1) res = (res * base) % mod;
        base = (base * base) % mod;
        exp /= 2;
    }
    return res;
}

void main() {
    // Publicly shared prime (p) and generator (g)
    immutable ulong p = 23, g = 5;

    // Alice's private key (a) and public key (A = g^a mod p)
    immutable ulong aPrivate = 6;
    immutable aPublic = modPow(g, aPrivate, p);

    // Bob's private key (b) and public key (B = g^b mod p)
    immutable ulong bPrivate = 15;
    immutable bPublic = modPow(g, bPrivate, p);

    // Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
    immutable aliceSecret = modPow(bPublic, aPrivate, p);
    immutable bobSecret = modPow(aPublic, bPrivate, p);

    writefln("Alice's Secret: %d", aliceSecret);
    writefln("Bob's Secret: %d", bobSecret);
}
