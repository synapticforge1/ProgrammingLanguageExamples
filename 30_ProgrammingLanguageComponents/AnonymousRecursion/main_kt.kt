// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. The RC code requires n >= 0 and counts with an accumulator; this one returns null for a negative n.
fun fib(n: Int): Int? {
    if (n < 0) return null
    fun fib(k: Int, a: Int, b: Int): Int =
        if (k == 0) a else fib(k - 1, b, a + b)
    return fib(n, 0, 1)
}

fun main() {
    for (n in listOf(-1, 0, 1, 2, 3, 4, 5, 10)) {
        println("Fib($n) = ${fib(n) ?: "None"}")
    }
}
