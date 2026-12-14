// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_py.py.
uint64 mod_pow(uint64 base0, uint64 exp0, uint64 modulus) {
	uint64 b = base0 % modulus;
	uint64 e = exp0;
	uint64 res = 1;
	while (e > 0) {
		if (e % 2 == 1) {
			res = (res * b) % modulus;
		}
		b = (b * b) % modulus;
		e /= 2;
	}
	return res;
}

void main() {
	// Publicly shared prime (p) and generator (g)
	uint64 p = 23;
	uint64 g = 5;

	// Alice's private key (a) and public key (A = g^a mod p)
	uint64 a_private = 6;
	uint64 a_public = mod_pow(g, a_private, p);

	// Bob's private key (b) and public key (B = g^b mod p)
	uint64 b_private = 15;
	uint64 b_public = mod_pow(g, b_private, p);

	// Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
	uint64 alice_secret = mod_pow(b_public, a_private, p);
	uint64 bob_secret = mod_pow(a_public, b_private, p);

	print("Alice's Secret: %llu\n", alice_secret);
	print("Bob's Secret: %llu\n", bob_secret);
}
