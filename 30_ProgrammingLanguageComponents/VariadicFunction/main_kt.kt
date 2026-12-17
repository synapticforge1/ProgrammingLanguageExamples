// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), with the keyboard input replaced by a fixed array. See ATTRIBUTION.md.
fun variadic(vararg va: String) {
    for (v in va) println(v)
}

fun main() {
    variadic("Mary", "had", "a", "little", "lamb")
    val va = arrayOf("Rosetta", "Code", "Is", "Awesome!")
    variadic(*va)
}
