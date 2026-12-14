// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main(args: Array<String>) {
    // build
    val dim = arrayOf(4, 5)
    val array = Array(dim[0], { IntArray(dim[1]) } )

    // fill
    array.forEachIndexed { i, it ->
        it.indices.forEach { j ->
            it[j] = 1 + i + j
        }
    }

    // print
    array.forEach { println("[ " + it.joinToString(", ") + " ]") }
}
