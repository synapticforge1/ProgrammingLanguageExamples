// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// version 1.1.3
fun vigenere(text: String, key: String, encrypt: Boolean = true): String {
    val t = if (encrypt) text.uppercase() else text
    val sb = StringBuilder()
    var ki = 0
    for (c in t) {
        if (c !in 'A'..'Z') continue
        val ci = if (encrypt)
            (c.code + key[ki].code - 130) % 26
        else
            (c.code - key[ki].code + 26) % 26
        sb.append((ci + 65).toChar())
        ki = (ki + 1) % key.length
    }
    return sb.toString()
}

fun main() {
    val key = "VIGENERECIPHER"
    val text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!"
    val encoded = vigenere(text, key)
    val decoded = vigenere(encoded, key, false)
    println(text)
    println("Encrypted: $encoded")
    println("Decrypted: $decoded")
}
