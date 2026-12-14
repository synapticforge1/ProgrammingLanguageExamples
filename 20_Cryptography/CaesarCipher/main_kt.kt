// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
object Caesar {
    fun encrypt(s: String, key: Int): String {
        val offset = key % 26
        if (offset == 0) return s
        var d: Char
        val chars = CharArray(s.length) 
        for ((index, c) in s.withIndex()) {
            if (c in 'A'..'Z') {
                d = c + offset
                if (d > 'Z') d -= 26
            }
            else if (c in 'a'..'z') {
                d = c + offset
                if (d > 'z') d -= 26
            }
            else
                d = c
            chars[index] = d
        } 
        return chars.joinToString("")
    }
    
    fun decrypt(s: String, key: Int): String {
        return encrypt(s, 26 - key)
    }
}

fun main(args: Array<String>) {
    // The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
    println(Caesar.encrypt("HI", 2))
    println(Caesar.encrypt("HI", 20))

    val msg = "The quick brown fox jumped over the lazy dogs"
    val encoded = Caesar.encrypt(msg, 11)
    println(msg)
    println(encoded)
    println(Caesar.decrypt(encoded, 11))
}
