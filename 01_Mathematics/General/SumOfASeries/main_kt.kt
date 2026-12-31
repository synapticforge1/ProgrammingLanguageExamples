// Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Locale

fun main() {
    val n = 1000
    val sum = (1..n).sumOf { 1.0 / (it * it) }
    println(String.format(Locale.ROOT, "%.14f", sum))
}
