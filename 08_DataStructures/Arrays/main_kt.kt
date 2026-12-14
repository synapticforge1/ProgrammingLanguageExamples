// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), with a main added for the shared test data. See ATTRIBUTION.md.
fun main(x: Array<String>) {
    var a = arrayOf(1)
    a += 3
    a[0] = 2
    println(a[0])
}
