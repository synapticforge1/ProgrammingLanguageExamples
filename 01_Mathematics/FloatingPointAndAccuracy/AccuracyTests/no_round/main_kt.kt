// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
fun show(first: Int, last: Int) {
    for (n in first..last) {
        println(n / 9.0)
    }
}

fun main() {
    show(1, 18)
    show(56998, 57006)
}
