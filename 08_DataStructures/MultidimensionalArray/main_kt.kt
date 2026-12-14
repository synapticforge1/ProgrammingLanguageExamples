// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (the Rosetta Code Kotlin solution shows the 4-D array task, which the shared output does not cover). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A 2-D array kept in one flat list; `fortran` selects column-major (order='F') storage.
class Matrix(val data: List<Int>, val rows: Int, val cols: Int, val fortran: Boolean) {
    fun get(i: Int, j: Int): Int = data[if (fortran) j * rows + i else i * cols + j]
}

fun formatVec(v: List<Int>): String = "[" + v.joinToString(" ") + "]"

fun printMatrix(name: String, m: Matrix) {
    println("$name:")
    for (i in 0 until m.rows) {
        val row = (0 until m.cols).map { j -> m.get(i, j) }
        println((if (i == 0) "[" else " ") + formatVec(row) + (if (i == m.rows - 1) "]" else ""))
    }
    println()
}

// a.reshape(-1): row by row (C order)
fun reshape(m: Matrix): List<Int> =
    (0 until m.rows).flatMap { i -> (0 until m.cols).map { j -> m.get(i, j) } }

// a.reshape(-1, order='F'): column by column
fun reshapeOrderF(m: Matrix): List<Int> =
    (0 until m.cols).flatMap { j -> (0 until m.rows).map { i -> m.get(i, j) } }

fun main() {
    val a = Matrix(listOf(1, 2, 3, 4), 2, 2, false) // stored 1 2 3 4, row-major
    val b = Matrix(listOf(1, 3, 2, 4), 2, 2, true) // same values, stored column-major

    printMatrix("a", a)
    printMatrix("b", b)
    println("reshaped a:\n${formatVec(reshape(a))}\n")
    println("reshaped b:\n${formatVec(reshape(b))}\n")
    println("reshaped b order a:\n${formatVec(reshapeOrderF(b))}")
}
