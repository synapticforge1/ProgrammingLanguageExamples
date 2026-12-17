// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Written for this collection from the steps of main_py.py; the Rosetta Code Kotlin solution (lateinit and TODO) shows exceptions and a lateinit property cannot be reset, so its code is not reused. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Kotlin forbids reading an unassigned local and a null in a non-nullable type; Any? holds null for "undefined".
var name: Any? = null

fun check(which: String) {
    if (name == null) println("name is undefined at $which check")
}

fun main() {
    check("first")
    name = "Chocolate"
    check("second")
    name = null
    check("third")
    name = 42
    check("fourth")
    println("Done")
}
