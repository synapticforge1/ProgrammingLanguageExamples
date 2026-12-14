// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_go.go.
package main

import "core:fmt"

mod_pow :: proc(base0, exp0, mod: u64) -> u64 {
	base := base0 % mod
	exp := exp0
	res: u64 = 1
	for exp > 0 {
		if exp % 2 == 1 {
			res = (res * base) % mod
		}
		base = (base * base) % mod
		exp /= 2
	}
	return res
}

main :: proc() {
	// Publicly shared prime (p) and generator (g)
	p: u64 = 23
	g: u64 = 5

	// Alice's private key (a) and public key (A = g^a mod p)
	a_private: u64 = 6
	a_public := mod_pow(g, a_private, p)

	// Bob's private key (b) and public key (B = g^b mod p)
	b_private: u64 = 15
	b_public := mod_pow(g, b_private, p)

	// Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
	alice_secret := mod_pow(b_public, a_private, p)
	bob_secret := mod_pow(a_public, b_private, p)

	fmt.printf("Alice's Secret: %d\n", alice_secret)
	fmt.printf("Bob's Secret: %d\n", bob_secret)
}
