// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (the Rosetta Code Kotlin solution uses a different elimination, whose last digits differ, so every language follows main_py.py). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode

// 14 significant digits, an exact tie going to the even digit (D74); Double.toString is the shortest form
fun fmt(x: Double): String =
    BigDecimal(x).round(MathContext(14, RoundingMode.HALF_EVEN)).toDouble().toString()

// Lower Upper Decomposition (in place); null for a singular matrix
fun ludcmp(A: Array<DoubleArray>): IntArray? {
    val n = A.size
    val idx = IntArray(n) // Output vector with row permutations from partial pivoting
    val vv = DoubleArray(n) // Scaling information
    for (i in 0 until n) {
        var max = 0.0
        for (j in 0 until n) {
            val temp = Math.abs(A[i][j])
            if (temp > max) max = temp
        }
        if (max == 0.0) return null // Singular Matrix!
        vv[i] = 1 / max // Scaling
    }
    val tiny = 1e-20 // in case pivot element is zero
    var i = 0
    while (true) {
        for (j in 0 until i) {
            var sum = A[j][i]
            for (k in 0 until j) sum -= A[j][k] * A[k][i]
            A[j][i] = sum
        }
        var jmax = 0
        var max = 0.0
        for (j in i until n) {
            var sum = A[j][i]
            for (k in 0 until i) sum -= A[j][k] * A[k][i]
            A[j][i] = sum
            val temp = vv[j] * Math.abs(sum)
            if (temp >= max) {
                max = temp
                jmax = j
            }
        }
        if (i <= jmax) {
            for (j in 0 until n) {
                val temp = A[jmax][j]
                A[jmax][j] = A[i][j]
                A[i][j] = temp
            }
            vv[jmax] = vv[i]
        }
        idx[i] = jmax
        if (i == n - 1) break
        var temp = A[i][i]
        if (temp == 0.0) { temp = tiny; A[i][i] = temp }
        temp = 1 / temp
        for (j in i + 1 until n) A[j][i] *= temp
        i++
    }
    return idx
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
fun lubksb(A: Array<DoubleArray>, idx: IntArray, b: DoubleArray) {
    val n = idx.size
    var ii = -1
    for (i in 0 until n) {
        val ix = idx[i]
        var sum = b[ix]
        b[ix] = b[i]
        if (ii > -1) {
            for (j in ii until i) sum -= A[i][j] * b[j]
        } else if (sum != 0.0) {
            ii = i
        }
        b[i] = sum
    }
    for (i in n - 1 downTo 0) {
        var sum = b[i]
        for (j in i + 1 until n) sum -= A[i][j] * b[j]
        b[i] = sum / A[i][i]
    }
}

fun main() {
    val A = arrayOf(
        doubleArrayOf(1.00, 0.00, 0.00, 0.00, 0.00, 0.00),
        doubleArrayOf(1.00, 0.63, 0.39, 0.25, 0.16, 0.10),
        doubleArrayOf(1.00, 1.26, 1.58, 1.98, 2.49, 3.13),
        doubleArrayOf(1.00, 1.88, 3.55, 6.70, 12.62, 23.80),
        doubleArrayOf(1.00, 2.51, 6.32, 15.88, 39.90, 100.28),
        doubleArrayOf(1.00, 3.14, 9.87, 31.01, 97.41, 306.02)
    )
    val b = doubleArrayOf(-0.01, 0.61, 0.91, 0.99, 0.60, 0.02)
    val idx = ludcmp(A) ?: return
    lubksb(A, idx, b)
    println("[" + b.joinToString(", ") { fmt(it) } + "]")
}
