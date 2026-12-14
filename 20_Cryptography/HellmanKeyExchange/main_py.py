# Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
# Existing Python version from this collection (written before the 18-language conversion).
def diffie_hellman():
    # Publicly shared prime (p) and generator (g)
    p = 23
    g = 5

    # Alice's private key (a) and public key (A = g^a mod p)
    a_private = 6
    a_public = pow(g, a_private, p)

    # Bob's private key (b) and public key (B = g^b mod p)
    b_private = 15
    b_public = pow(g, b_private, p)

    # Exchange public keys and calculate shared secret
    # Alice calculates: s = B^a mod p
    alice_secret = pow(b_public, a_private, p)

    # Bob calculates: s = A^b mod p
    bob_secret = pow(a_public, b_private, p)

    print(f"Alice's Secret: {alice_secret}")
    print(f"Bob's Secret: {bob_secret}")

if __name__ == '__main__':
    diffie_hellman()