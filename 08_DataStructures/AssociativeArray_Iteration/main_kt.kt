// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), with a main added for the shared test data. See ATTRIBUTION.md.
fun main() {
    val map = mapOf("hello" to 13, "world" to 31, "!" to 71)

    with(map) {
        forEach { println("key = ${it.key}, value = ${it.value}") }
        keys.forEach { println("key = $it") }
        for (key in keys) println("key = $key")
        values.forEach { println("value = $it") }
    }
}
