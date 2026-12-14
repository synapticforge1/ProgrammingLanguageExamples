// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main(args: Array<String>) {
    val data = listOf(1, 2, 3, "a", "b", "c", 2, 3, 4, "b", "c", "d")
    val set = data.distinct()

    println(set.joinToString(", ", "[", "]") { if (it is String) "'$it'" else it.toString() })
}
