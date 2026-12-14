// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_c.c. Output goes through console.log under the WASI shim; no data files, single-threaded.
function modPow(base0: u64, exp0: u64, mod: u64): u64 {
  let base: u64 = base0 % mod;
  let exp: u64 = exp0;
  let res: u64 = 1;
  while (exp > 0) {
    if (exp % 2 == 1) res = (res * base) % mod;
    base = (base * base) % mod;
    exp /= 2;
  }
  return res;
}

// Publicly shared prime (p) and generator (g)
const p: u64 = 23;
const g: u64 = 5;

// Alice's private key (a) and public key (A = g^a mod p)
const aPrivate: u64 = 6;
const aPublic: u64 = modPow(g, aPrivate, p);

// Bob's private key (b) and public key (B = g^b mod p)
const bPrivate: u64 = 15;
const bPublic: u64 = modPow(g, bPrivate, p);

// Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
const aliceSecret: u64 = modPow(bPublic, aPrivate, p);
const bobSecret: u64 = modPow(aPublic, bPrivate, p);

console.log("Alice's Secret: " + aliceSecret.toString());
console.log("Bob's Secret: " + bobSecret.toString());
