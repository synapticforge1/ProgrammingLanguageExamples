import kotlin.math.abs
import kotlin.math.sqrt

typealias Matrix = Array<Array<Complex>>

data class Complex(val real: Double, val imaginary: Double) {
    operator fun plus(other: Complex) = Complex(real + other.real, imaginary + other.imaginary)
    operator fun times(other: Complex) = Complex(real * other.real - imaginary * other.imaginary, real * other.imaginary + imaginary * other.real)
    fun conjugate() = Complex(real, -imaginary)
}

fun conjugateTranspose(m: Matrix): Matrix =
    Array(m[0].size) { i -> Array(m.size) { j -> m[j][i].conjugate() } }

fun mmul(ma: Matrix, mb: Matrix): Matrix {
    val result = Array(ma.size) { Array(mb[0].size) { Complex(0.0, 0.0) } }
    for (i in ma.indices) {
        for (j in mb[0].indices) {
            for (k in mb.indices) {
                result[i][j] += ma[i][k] * mb[k][j]
            }
        }
    }
    return result
}

fun mi(size: Int): Matrix {
    val m = Array(size) { Array(size) { Complex(0.0, 0.0) } }
    for (i in 0 until size) {
        m[i][i] = Complex(1.0, 0.0)
    }
    return m
}

fun allSame(vector: Array<Complex>): Boolean {
    val first = vector[0]
    return vector.all { it == first }
}

fun allNearSame(vector: Array<Complex>, eps: Double = 1e-14): Boolean {
    val first = vector[0]
    return vector.all { abs(first.real - it.real) < eps && abs(first.imaginary - it.imaginary) < eps }
}

fun isequal(matrices: Array<Matrix>, eps: Double = 1e-14): Boolean {
    val x = matrices.map { it.size }
    if (!allSame(x.toTypedArray())) return false
    val y = matrices.map { it[0].size }
    if (!allSame(y.toTypedArray())) return false
    for (s in 0 until x[0]) {
        for (t in 0 until y[0]) {
            if (!allNearSame(matrices.map { it[s][t] }.toTypedArray(), eps)) return false
        }
    }
    return true
}

fun isHermitian(m: Matrix, ct: Matrix): Boolean = isequal(arrayOf(m, ct))

fun isNormal(m: Matrix, ct: Matrix): Boolean = isequal(arrayOf(mmul(m, ct), mmul(ct, m)))

fun isUnitary(m: Matrix, ct: Matrix): Boolean {
    val mct = mmul(m, ct)
    val ctm = mmul(ct, m)
    val ident = mi(mct.size)
    return isequal(arrayOf(mct, ctm, ident))
}

fun printm(comment: String, m: Matrix) {
    println(comment)
    val fields = m.map { row -> row.map { "${it.real}%+${it.imaginary}j" } }
    val width = fields.flatten().maxOf { it.length }
    val lines = fields.map { row -> row.joinToString(", ") { it.padStart(width, ' ') } }
    println(lines.joinToString("\n"))
}

fun main() {
    val matrices = arrayOf(
        arrayOf(
            arrayOf(Complex(3.0, 0.0), Complex(2.0, 1.0)),
            arrayOf(Complex(2.0, -1.0), Complex(1.0, 0.0))
        ),
        arrayOf(
            arrayOf(Complex(1.0, 0.0), Complex(1.0, 0.0), Complex(0.0, 0.0)),
            arrayOf(Complex(0.0, 0.0), Complex(1.0, 0.0), Complex(1.0, 0.0)),
            arrayOf(Complex(1.0, 0.0), Complex(0.0, 0.0), Complex(1.0, 0.0))
        ),
        arrayOf(
            arrayOf(Complex(sqrt(2.0) / 2, 0.0), Complex(sqrt(2.0) / 2, 0.0), Complex(0.0, 0.0)),
            arrayOf(Complex(0.0, sqrt(2.0) / 2), Complex(0.0, -sqrt(2.0) / 2), Complex(0.0, 0.0)),
            arrayOf(Complex(0.0, 0.0), Complex(0.0, 0.0), Complex(0.0, 1.0))
        )
    )

    matrices.forEach { matrix ->
        printm("\nMatrix:", matrix)
        val ct = conjugateTranspose(matrix)
        printm("Its conjugate transpose:", ct)
        println("Hermitian? ${isHermitian(matrix, ct)}.")
        println("Normal?    ${isNormal(matrix, ct)}.")
        println("Unitary?   ${isUnitary(matrix, ct)}.")
    }
}


