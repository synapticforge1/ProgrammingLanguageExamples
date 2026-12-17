// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun makeList(sep: String): String {
    var count = 0
    fun makeItem(item: String): String {
        count++
        return "$count$sep$item\n"
    }
    return makeItem("first") + makeItem("second") + makeItem("third")
}

fun main() {
    print(makeList(". "))
}
