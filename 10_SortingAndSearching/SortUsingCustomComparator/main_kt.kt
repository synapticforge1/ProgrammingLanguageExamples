// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main() {
    val strings = listOf("Here", "are", "some", "sample", "strings", "to", "be", "sorted")

    val sorted = strings.sortedWith { a, b ->
            compareValues(b.length, a.length).let {
                if (it == 0) compareValues(a.lowercase(), b.lowercase())
                else it
            }
        }

    println(sorted.joinToString(" "))
}
