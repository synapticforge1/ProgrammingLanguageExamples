// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun main() {
    val n = 5
    val identity = Array(n) { i ->
        IntArray(n) { j -> 
            if (i == j) 1 else 0
        }
    }

    print("\nIdentity_Matrix_n5: \n\n")
    for (row in identity) println("[" + row.joinToString(", ") + "]")
}
