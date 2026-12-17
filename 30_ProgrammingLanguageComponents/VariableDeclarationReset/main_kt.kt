// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Transliterated from main_java.java (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fun main() {
    val s = intArrayOf(1, 2, 2, 3, 4, 4, 5)

    // There is no output as 'prev' is created anew each time
    // around the loop and set to zero.
    for (i in s.indices) {
        val curr = s[i]
        var prev = 0
        if (i > 0 && curr == prev) println(i)
        prev = curr
    }

    // Now 'gprev' is used and reassigned
    // each time around the loop producing the desired output.
    var gprev = 0
    for (i in s.indices) {
        val curr = s[i]
        if (i > 0 && curr == gprev) println(i)
        gprev = curr
    }
}
