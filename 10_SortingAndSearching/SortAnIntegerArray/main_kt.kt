// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main() {
   val ints = intArrayOf(2, 4, 3, 1, 2)
   println(ints.joinToString(" "))
   ints.sort()
   println(ints.joinToString(" "))
}
