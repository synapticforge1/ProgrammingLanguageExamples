# Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def mod_pow(base: Int, exp: Int, mod: Int) -> Int:
    var result = 1
    var b = base % mod
    var e = exp
    while e > 0:
        if e % 2 == 1:
            result = result * b % mod
        b = b * b % mod
        e //= 2
    return result


def main():
    # Publicly shared prime (p) and generator (g)
    var p = 23
    var g = 5

    # Alice's private key (a) and public key (A = g^a mod p)
    var a_private = 6
    var a_public = mod_pow(g, a_private, p)

    # Bob's private key (b) and public key (B = g^b mod p)
    var b_private = 15
    var b_public = mod_pow(g, b_private, p)

    # Alice calculates: s = B^a mod p
    var alice_secret = mod_pow(b_public, a_private, p)

    # Bob calculates: s = A^b mod p
    var bob_secret = mod_pow(a_public, b_private, p)

    print("Alice's Secret:", alice_secret)
    print("Bob's Secret:", bob_secret)
