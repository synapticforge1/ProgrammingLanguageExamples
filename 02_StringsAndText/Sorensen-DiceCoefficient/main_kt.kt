// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.File
import java.io.PrintStream

// convert a phrase into a count of bigram tokens of its words
fun tokenizetext(txt: String): HashMap<String, Int> {
    val tokens = HashMap<String, Int>()
    for (wrd in txt.lowercase().split(' ')) {
        val r = wrd.codePoints().toArray()
        if (r.size == 1) {
            tokens.merge(wrd, 1, Int::plus)
        } else {
            for (i in 0 until r.size - 1) tokens.merge(String(r, i, 2), 1, Int::plus)
        }
    }
    return tokens
}

// Sorenson-Dice similarity of multisets
fun sorensonDice(text1: String, text2: String): Double {
    val bc1 = tokenizetext(text1)
    val bc2 = tokenizetext(text2)
    var inter = 0
    for ((k, n) in bc1) inter += minOf(n, bc2[k] ?: 0)
    return 2.0 * inter / (bc1.values.sum() + bc2.values.sum())
}

fun main() {
    val out = PrintStream(System.out, false, "UTF-8")
    val alltasks = File("rsc/tasklist_sorenson.txt").readText(Charsets.UTF_8).split('\n')
    for (testtext in listOf("Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers")) {
        // value descending, ties by task text descending
        val taskvalues = alltasks.map { Pair(sorensonDice(testtext, it), it) }
            .sortedWith(compareByDescending<Pair<Double, String>> { it.first }.thenByDescending { it.second })
        out.print("\n$testtext:\n")
        for ((v, task) in taskvalues.take(5)) out.print(String.format("  %.6f  %s\n", v, task))
    }
    out.flush()
}
