// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_py.py.
using System;
using System.Numerics;

// Publicly shared prime (p) and generator (g)
BigInteger p = 23;
BigInteger g = 5;

// Alice's private key (a) and public key (A = g^a mod p)
BigInteger aPrivate = 6;
BigInteger aPublic = BigInteger.ModPow(g, aPrivate, p);

// Bob's private key (b) and public key (B = g^b mod p)
BigInteger bPrivate = 15;
BigInteger bPublic = BigInteger.ModPow(g, bPrivate, p);

// Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
BigInteger aliceSecret = BigInteger.ModPow(bPublic, aPrivate, p);
BigInteger bobSecret = BigInteger.ModPow(aPublic, bPrivate, p);

Console.WriteLine($"Alice's Secret: {aliceSecret}");
Console.WriteLine($"Bob's Secret: {bobSecret}");
