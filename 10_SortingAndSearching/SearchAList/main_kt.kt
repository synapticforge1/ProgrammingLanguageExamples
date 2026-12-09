// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main() {
    val haystack = listOf("Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo")
    for (needle in listOf("Washington", "Bush")) {
        val index = haystack.indexOf(needle)
        if (index == -1) println("$needle is not in haystack")
        else println("$index $needle")
    }
    // haystack.lastIndexOf(needle) gives the last occurrence instead of the first
}
