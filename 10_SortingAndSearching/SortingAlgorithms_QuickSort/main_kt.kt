// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), with a main added for the shared test data. See ATTRIBUTION.md.
fun <E : Comparable<E>> List<E>.qsort(): List<E> =
        if (size < 2) this
        else {
            val (less, high) = subList(1, size).partition { it < first() }
            less.qsort() + first() + high.qsort()
        }

fun main() {
    val a = listOf(4, 65, 2, -31, 0, 99, 2, 83, 782, 1)
    println(a.joinToString(" "))
    println(a.qsort().joinToString(" "))
}
