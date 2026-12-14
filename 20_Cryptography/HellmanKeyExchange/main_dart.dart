// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_py.py.
int modPow(int base, int exp, int mod) {
  int res = 1;
  base %= mod;
  while (exp > 0) {
    if (exp % 2 == 1) res = (res * base) % mod;
    base = (base * base) % mod;
    exp ~/= 2;
  }
  return res;
}

void main() {
  // Publicly shared prime (p) and generator (g)
  const p = 23;
  const g = 5;

  // Alice's private key (a) and public key (A = g^a mod p)
  const aPrivate = 6;
  final aPublic = modPow(g, aPrivate, p);

  // Bob's private key (b) and public key (B = g^b mod p)
  const bPrivate = 15;
  final bPublic = modPow(g, bPrivate, p);

  // Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
  final aliceSecret = modPow(bPublic, aPrivate, p);
  final bobSecret = modPow(aPublic, bPrivate, p);

  print("Alice's Secret: $aliceSecret");
  print("Bob's Secret: $bobSecret");
}
