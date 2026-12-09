// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main() {
    val cities = listOf("UK London", "US New York", "US Birmingham", "UK Birmingham")
    println("Original:")
    cities.forEach { println(it) }
    // sort by city
    println("\nWhen sorted by city:")
    cities.sortedBy { it.drop(3) }.forEach { println(it) }
    // sort by country
    println("\nWhen sorted by country:")
    cities.sortedBy { it.take(2) }.forEach { println(it) }
}
