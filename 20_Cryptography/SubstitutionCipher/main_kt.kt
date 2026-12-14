// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
object SubstitutionCipher {
    val printable = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#\$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\u000b\u000c"

    // shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
    fun minstdShuffle(s: String): String {
        val chars = s.toCharArray()
        var state = 1L
        for (i in chars.size - 1 downTo 1) {
            state = state * 48271L % 2147483647L
            val j = (state % (i + 1)).toInt()
            val t = chars[i]
            chars[i] = chars[j]
            chars[j] = t
        }
        return String(chars)
    }

    val key = minstdShuffle(printable)

    fun encode(s: String): String {
        val sb = StringBuilder()
        for (c in s) sb.append(key[printable.indexOf(c)])
        return sb.toString()
    }

    fun decode(s: String): String {
        val sb = StringBuilder()
        for (c in s) sb.append(printable[key.indexOf(c)])
        return sb.toString()
    }
}

fun main() {
    val original = "A simple example."
    val enc = SubstitutionCipher.encode(original)
    print("The original is: " + original + "\n")
    print("Encoding it with the key: " + SubstitutionCipher.key + "\n")
    print("Gives: " + enc + "\n")
    print("Decoding it by the same key gives: " + SubstitutionCipher.decode(enc) + "\n")
}
