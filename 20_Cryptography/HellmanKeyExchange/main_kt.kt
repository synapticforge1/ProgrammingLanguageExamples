// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_py.py.
fun modPow(base0: Long, exp0: Long, mod: Long): Long {
    var base = base0 % mod
    var exp = exp0
    var res = 1L
    while (exp > 0) {
        if (exp % 2 == 1L) res = (res * base) % mod
        base = (base * base) % mod
        exp /= 2
    }
    return res
}

fun main() {
    // Publicly shared prime (p) and generator (g)
    val p = 23L
    val g = 5L

    // Alice's private key (a) and public key (A = g^a mod p)
    val aPrivate = 6L
    val aPublic = modPow(g, aPrivate, p)

    // Bob's private key (b) and public key (B = g^b mod p)
    val bPrivate = 15L
    val bPublic = modPow(g, bPrivate, p)

    // Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
    val aliceSecret = modPow(bPublic, aPrivate, p)
    val bobSecret = modPow(aPublic, bPrivate, p)

    println("Alice's Secret: $aliceSecret")
    println("Bob's Secret: $bobSecret")
}
