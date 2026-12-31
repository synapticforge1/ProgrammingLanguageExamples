// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
fun main() {
    val a = intArrayOf(1, 2, 3, 4)
    val sum = a.sum()
    println(sum)
    val product = a.fold(1) { acc, i -> acc * i }
    println(product)
}
