// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun wordle(answer: String, guess: String): List<Int> {
    // 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
    val answerCopy = answer.toMutableList()
    val result = MutableList(guess.length) { 0 }
    for (i in guess.indices) {
        if (answer[i] == guess[i]) {
            answerCopy[i] = '\u0000'
            result[i] = 2
        }
    }
    for (i in guess.indices) {
        if (result[i] == 2) continue
        val index = answerCopy.indexOf(guess[i])
        if (index >= 0) {
            answerCopy[index] = '\u0000'
            result[i] = 1
        }
    }
    return result
}

fun wordleReport(target: String, guess: String): String {
    val names = listOf("gray", "amber", "green")
    if (target.length != 5) return "$target: Expected 5 character target."
    if (guess.length != 5) return "$guess: Expected 5 character guess."
    val scores = wordle(target, guess)
    return "$target -> $guess -> $scores -> " + scores.joinToString(" ") { names[it] }
}

fun main() {
    val pairs = listOf(
        "ALLOW" to "LOLLY", "CHANT" to "LATTE", "ROBIN" to "ALERT",
        "ROBIN" to "SONIC", "ROBIN" to "ROBIN", "BULLY" to "LOLLY",
        "ADAPT" to "SÅLÅD", "Ukraine" to "Ukraíne", "BBAAB" to "BBBBBAA",
        "BBAABBB" to "AABBBAA"
    )
    val out = java.io.PrintStream(System.out, true, "UTF-8")
    out.println("Target -> Guess -> Scores\n")
    for ((t, g) in pairs) out.println(wordleReport(t, g))
}
