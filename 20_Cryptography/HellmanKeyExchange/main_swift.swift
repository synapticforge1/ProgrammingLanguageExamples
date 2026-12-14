// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_py.py.
func modPow(_ base0: UInt64, _ exp0: UInt64, _ mod: UInt64) -> UInt64 {
    var base = base0 % mod
    var exp = exp0
    var res: UInt64 = 1
    while exp > 0 {
        if exp % 2 == 1 { res = (res * base) % mod }
        base = (base * base) % mod
        exp /= 2
    }
    return res
}

// Publicly shared prime (p) and generator (g)
let p: UInt64 = 23
let g: UInt64 = 5

// Alice's private key (a) and public key (A = g^a mod p)
let aPrivate: UInt64 = 6
let aPublic = modPow(g, aPrivate, p)

// Bob's private key (b) and public key (B = g^b mod p)
let bPrivate: UInt64 = 15
let bPublic = modPow(g, bPrivate, p)

// Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
let aliceSecret = modPow(bPublic, aPrivate, p)
let bobSecret = modPow(aPublic, bPrivate, p)

print("Alice's Secret: \(aliceSecret)")
print("Bob's Secret: \(bobSecret)")
