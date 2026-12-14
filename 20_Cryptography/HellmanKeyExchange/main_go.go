// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_py.py.
package main

import "fmt"

func modPow(base, exp, mod uint64) uint64 {
	res := uint64(1)
	base %= mod
	for exp > 0 {
		if exp%2 == 1 {
			res = (res * base) % mod
		}
		base = (base * base) % mod
		exp /= 2
	}
	return res
}

func main() {
	// Publicly shared prime (p) and generator (g)
	var p, g uint64 = 23, 5

	// Alice's private key (a) and public key (A = g^a mod p)
	var aPrivate uint64 = 6
	aPublic := modPow(g, aPrivate, p)

	// Bob's private key (b) and public key (B = g^b mod p)
	var bPrivate uint64 = 15
	bPublic := modPow(g, bPrivate, p)

	// Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
	aliceSecret := modPow(bPublic, aPrivate, p)
	bobSecret := modPow(aPublic, bPrivate, p)

	fmt.Printf("Alice's Secret: %d\n", aliceSecret)
	fmt.Printf("Bob's Secret: %d\n", bobSecret)
}
