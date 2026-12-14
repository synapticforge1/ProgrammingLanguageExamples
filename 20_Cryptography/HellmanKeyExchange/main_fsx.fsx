// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_cs.cs.
open System.Numerics

// Publicly shared prime (p) and generator (g)
let p = BigInteger 23
let g = BigInteger 5

// Alice's private key (a) and public key (A = g^a mod p)
let aPrivate = BigInteger 6
let aPublic = BigInteger.ModPow(g, aPrivate, p)

// Bob's private key (b) and public key (B = g^b mod p)
let bPrivate = BigInteger 15
let bPublic = BigInteger.ModPow(g, bPrivate, p)

// Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
let aliceSecret = BigInteger.ModPow(bPublic, aPrivate, p)
let bobSecret = BigInteger.ModPow(aPublic, bPrivate, p)

printfn "Alice's Secret: %O" aliceSecret
printfn "Bob's Secret: %O" bobSecret
