// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), the alternate generic version, adapted to the shared test data (the 3x3 matrix and the output format of main_py.py). See ATTRIBUTION.md.
typealias Matrix<T> = List<List<T>>

fun <T> Matrix<T>.transpose(): Matrix<T> {
    return (0 until this[0].size).map { x ->
        (this.indices).map { y ->
            this[y][x]
        }
    }
}

fun <T> printMatrix(label: String, m: Matrix<T>) {
    println("$label:")
    for (row in m) println("  $row")
    println()
}

fun main() {
    val m: Matrix<Int> = listOf(listOf(1, 2, 3), listOf(4, 5, 6), listOf(7, 8, 9))
    printMatrix("Original", m)
    printMatrix("Transposed", m.transpose())
}
