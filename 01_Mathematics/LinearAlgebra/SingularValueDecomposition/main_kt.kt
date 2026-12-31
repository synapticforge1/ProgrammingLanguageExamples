// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One-sided Jacobi method, needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74).
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.sqrt

// 14 significant digits, an exact tie going to the even digit (D74); Double.toString is the shortest form
fun fmt(x: Double) = BigDecimal(x).round(MathContext(14, RoundingMode.HALF_EVEN)).toDouble().toString()

fun rowText(r: DoubleArray) = r.joinToString(", ", "[", "]") { fmt(it) }

// returns u (m x n), sigma, vt (n x n) with a = u * diag(sigma) * vt
fun svd(a: Array<DoubleArray>): Triple<Array<DoubleArray>, DoubleArray, Array<DoubleArray>> {
    val m = a.size
    val n = a[0].size
    val w = Array(m) { a[it].clone() }
    val v = Array(n) { i -> DoubleArray(n) { j -> if (i == j) 1.0 else 0.0 } }
    for (sweep in 0 until 100) {
        var off = 0.0
        for (p in 0 until n - 1) {
            for (q in p + 1 until n) {
                var alpha = 0.0
                var beta = 0.0
                var gamma = 0.0
                for (i in 0 until m) {
                    alpha += w[i][p] * w[i][p]
                    beta += w[i][q] * w[i][q]
                    gamma += w[i][p] * w[i][q]
                }
                off = max(off, abs(gamma))
                if (alpha == 0.0 || beta == 0.0 || abs(gamma) <= 1e-14 * sqrt(alpha * beta)) continue
                val zeta = (beta - alpha) / (2.0 * gamma)
                val t = Math.copySign(1.0 / (abs(zeta) + sqrt(1.0 + zeta * zeta)), zeta)
                val c = 1.0 / sqrt(1.0 + t * t)
                val s = c * t
                for (i in 0 until m) {
                    val wp = w[i][p]
                    val wq = w[i][q]
                    w[i][p] = c * wp - s * wq
                    w[i][q] = s * wp + c * wq
                }
                for (i in 0 until n) {
                    val vp = v[i][p]
                    val vq = v[i][q]
                    v[i][p] = c * vp - s * vq
                    v[i][q] = s * vp + c * vq
                }
            }
        }
        if (off < 1e-13) break
    }
    val sg = DoubleArray(n)
    val uu = Array(m) { DoubleArray(n) }
    for (j in 0 until n) {
        var norm = 0.0
        for (i in 0 until m) norm += w[i][j] * w[i][j]
        sg[j] = sqrt(norm)
        if (sg[j] > 0.0) for (i in 0 until m) uu[i][j] = w[i][j] / sg[j]
    }
    val order = (0 until n).sortedByDescending { sg[it] }   // stable
    val u = Array(m) { DoubleArray(n) }
    val vt = Array(n) { DoubleArray(n) }
    val sigma = DoubleArray(n)
    for ((nj, oj) in order.withIndex()) {
        sigma[nj] = sg[oj]
        for (i in 0 until m) u[i][nj] = uu[i][oj]
        for (i in 0 until n) vt[nj][i] = v[i][oj]
    }
    for (j in 0 until n) {
        var first = 0.0
        for (i in 0 until m) if (abs(u[i][j]) > 1e-9) { first = u[i][j]; break }
        if (first < 0.0) {
            for (i in 0 until m) u[i][j] = -u[i][j]
            for (i in 0 until n) vt[j][i] = -vt[j][i]
        }
    }
    return Triple(u, sigma, vt)
}

fun main() {
    val data = listOf(
        arrayOf(doubleArrayOf(3.0, 0.0), doubleArrayOf(4.0, 5.0)),
        arrayOf(doubleArrayOf(1.0, 2.0), doubleArrayOf(4.0, 5.0), doubleArrayOf(5.0, 3.0)),
    )
    for ((idx, a) in data.withIndex()) {
        val m = a.size
        val n = a[0].size
        val (u, sigma, vt) = svd(a)
        if (idx > 0) println()
        println("A ($m x $n):")
        for (r in a) println(rowText(r))
        println("\nU Factor:")
        for (r in u) println(rowText(r))
        println("\nSingular Values:")
        println(rowText(sigma))
        println("\nVT Factor:")
        for (r in vt) println(rowText(r))
        var err = 0.0
        for (i in 0 until m) for (j in 0 until n) {
            var sum = 0.0
            for (k in 0 until n) sum += u[i][k] * sigma[k] * vt[k][j]
            err = max(err, abs(sum - a[i][j]))
        }
        println("\nU * Sigma * VT reproduces A: " + (if (err < 1e-12) "yes" else "no"))
    }
}
