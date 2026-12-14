# Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
# Transliterated from main_py.py.
function modpow(base, exp, mod)
    res = 1
    base %= mod
    while exp > 0
        if exp % 2 == 1
            res = (res * base) % mod
        end
        base = (base * base) % mod
        exp ÷= 2
    end
    return res
end

function diffie_hellman()
    # Publicly shared prime (p) and generator (g)
    p = 23
    g = 5

    # Alice's private key (a) and public key (A = g^a mod p)
    a_private = 6
    a_public = modpow(g, a_private, p)

    # Bob's private key (b) and public key (B = g^b mod p)
    b_private = 15
    b_public = modpow(g, b_private, p)

    # Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
    alice_secret = modpow(b_public, a_private, p)
    bob_secret = modpow(a_public, b_private, p)

    println("Alice's Secret: $alice_secret")
    println("Bob's Secret: $bob_secret")
end

diffie_hellman()
