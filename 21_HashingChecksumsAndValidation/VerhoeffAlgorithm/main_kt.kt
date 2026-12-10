// Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
val multiplicationTable = arrayOf(
    intArrayOf(0, 1, 2, 3, 4, 5, 6, 7, 8, 9),
    intArrayOf(1, 2, 3, 4, 0, 6, 7, 8, 9, 5),
    intArrayOf(2, 3, 4, 0, 1, 7, 8, 9, 5, 6),
    intArrayOf(3, 4, 0, 1, 2, 8, 9, 5, 6, 7),
    intArrayOf(4, 0, 1, 2, 3, 9, 5, 6, 7, 8),
    intArrayOf(5, 9, 8, 7, 6, 0, 4, 3, 2, 1),
    intArrayOf(6, 5, 9, 8, 7, 1, 0, 4, 3, 2),
    intArrayOf(7, 6, 5, 9, 8, 2, 1, 0, 4, 3),
    intArrayOf(8, 7, 6, 5, 9, 3, 2, 1, 0, 4),
    intArrayOf(9, 8, 7, 6, 5, 4, 3, 2, 1, 0),
)

val inv = intArrayOf(0, 4, 3, 2, 1, 5, 6, 7, 8, 9)

val permutationTable = arrayOf(
    intArrayOf(0, 1, 2, 3, 4, 5, 6, 7, 8, 9),
    intArrayOf(1, 5, 7, 6, 2, 8, 3, 0, 9, 4),
    intArrayOf(5, 8, 0, 3, 7, 9, 6, 1, 4, 2),
    intArrayOf(8, 9, 1, 6, 0, 4, 3, 5, 2, 7),
    intArrayOf(9, 4, 5, 3, 1, 2, 6, 8, 7, 0),
    intArrayOf(4, 2, 8, 6, 5, 7, 3, 9, 0, 1),
    intArrayOf(2, 7, 9, 3, 8, 0, 6, 4, 1, 5),
    intArrayOf(7, 0, 4, 6, 9, 1, 3, 2, 5, 8),
)

// Validation: true if the last digit of n is a correct check digit.
// Check digit mode: returns the check digit for n. n is a digit string (any length).
fun verhoeffChecksum(n: String, validate: Boolean, terse: Boolean, verbose: Boolean): Any {
    if (verbose) {
        println("\n${if (validate) "Validation" else "Check digit"} calculations for $n:\n\n i  ni  p[i,ni]   c\n------------------")
    }
    var c = 0
    val dig = (if (validate) n else n + "0").reversed()
    for (i in dig.indices) {
        val ni = dig[i] - '0'
        val p = permutationTable[i % 8][ni]
        c = multiplicationTable[c][p]
        if (verbose) {
            println("${i.toString().padStart(2)}  ${dig[i]}      $p    $c")
        }
    }
    if (verbose && !validate) {
        println("\ninv($c) = ${inv[c]}")
    }
    if (!terse) {
        if (validate) {
            println("\nThe validation for '$n' is ${if (c == 0) "correct" else "incorrect"}.")
        } else {
            println("\nThe check digit for '$n' is ${inv[c]}.")
        }
    }
    return if (validate) c == 0 else inv[c]
}

fun main() {
    data class Case(val n: String, val validate: Boolean, val terse: Boolean, val verbose: Boolean)
    val testCases = listOf(
        Case("236", false, false, true),
        Case("2363", true, false, true),
        Case("2369", true, false, true),
        Case("12345", false, false, true),
        Case("123451", true, false, true),
        Case("123459", true, false, true),
        Case("123456789012", false, false, false),
        Case("1234567890120", true, false, false),
        Case("1234567890129", true, false, false),
    )
    for (t in testCases) {
        verhoeffChecksum(t.n, t.validate, t.terse, t.verbose)
    }
}
