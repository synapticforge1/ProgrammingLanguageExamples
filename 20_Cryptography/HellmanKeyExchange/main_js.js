// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_py.py.
function modPow(base, exp, mod) {
  let res = 1n;
  base %= mod;
  while (exp > 0n) {
    if (exp % 2n === 1n) res = (res * base) % mod;
    base = (base * base) % mod;
    exp /= 2n;
  }
  return res;
}

function diffieHellman() {
  // Publicly shared prime (p) and generator (g)
  const p = 23n;
  const g = 5n;

  // Alice's private key (a) and public key (A = g^a mod p)
  const aPrivate = 6n;
  const aPublic = modPow(g, aPrivate, p);

  // Bob's private key (b) and public key (B = g^b mod p)
  const bPrivate = 15n;
  const bPublic = modPow(g, bPrivate, p);

  // Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
  const aliceSecret = modPow(bPublic, aPrivate, p);
  const bobSecret = modPow(aPublic, bPrivate, p);

  console.log(`Alice's Secret: ${aliceSecret}`);
  console.log(`Bob's Secret: ${bobSecret}`);
}

diffieHellman();
