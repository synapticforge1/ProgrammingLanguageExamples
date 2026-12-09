// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
inline fun <reified T : Comparable<T>> sortThree(x: T, y: T, z: T): Triple<T, T, T> {
    val a = arrayOf(x, y, z)
    a.sort()
    return Triple(a[0], a[1], a[2])
}

fun <T> printThree(label: String, x: T, y: T, z: T) = println("$label x = $x; y = $y; z = $z")

fun main() {
    var x = "lions, tigers, and"
    var y = "bears, oh my!"
    var z = """(from the "Wizard of OZ")"""
    printThree("Before:", x, y, z)
    val t = sortThree(x, y, z)
    x = t.first
    y = t.second
    z = t.third
    printThree("After: ", x, y, z)

    var x2 = 77444
    var y2 = -12
    var z2 = 0
    printThree("Before:", x2, y2, z2)
    val t2 = sortThree(x2, y2, z2)
    x2 = t2.first
    y2 = t2.second
    z2 = t2.third
    printThree("After: ", x2, y2, z2)
}
