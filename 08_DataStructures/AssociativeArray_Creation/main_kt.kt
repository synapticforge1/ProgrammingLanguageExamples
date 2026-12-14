// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
data class Triple(val gold: Int, val silver: Int, val bronze: Int)

fun main() {
    // map definition (mapOf keeps insertion order)
    val olympicMedals = mapOf(
        "United States" to Triple(1072, 859, 749),
        "Soviet Union" to Triple(473, 376, 355),
        "Great Britain" to Triple(246, 276, 284),
        "Germany" to Triple(252, 260, 270)
    )

    // iterate over key, value pairs:
    for ((country, medals) in olympicMedals)
        println("$country: Triple(gold=${medals.gold}, silver=${medals.silver}, bronze=${medals.bronze})")
}
