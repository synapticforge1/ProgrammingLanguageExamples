// Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main(args: Array<String>) {
    var s = "12345678"
    s = "0" + s
    println(s)

    // It's also possible to use this standard library function
    // though this is not what it's really intended for:
    // println("12345678".prependIndent("0"))
}
