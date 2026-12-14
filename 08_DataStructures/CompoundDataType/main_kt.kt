// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
data class Point(var x: Double, var y: Double)

fun main() {
    val p = Point(1.0, 2.5)
    println("x=${p.x}, y=${p.y}")
}
