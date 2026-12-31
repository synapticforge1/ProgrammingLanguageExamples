// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.PrintStream
import java.math.BigDecimal
import java.math.RoundingMode
import kotlin.math.sqrt

typealias Mat = Array<DoubleArray>

fun zeros(m: Int, n: Int): Mat = Array(m) { DoubleArray(n) }

fun eye(n: Int): Mat {
    val a = zeros(n, n)
    for (i in 0 until n) a[i][i] = 1.0
    return a
}

fun matmul(a: Mat, b: Mat): Mat {
    val c = zeros(a.size, b[0].size)
    for (i in a.indices) for (j in b[0].indices) for (k in b.indices) c[i][j] += a[i][k] * b[k][j]
    return c
}

// H = I - 2/(v^T v) v v^T, with v = a / (a0 + sign(a0) |a|) and v0 = 1
fun makeHouseholder(a: DoubleArray): Mat {
    var s = 0.0
    for (x in a) s += x * x
    val norm = sqrt(s)
    val d = a[0] + (if (a[0] >= 0) norm else -norm)
    val v = DoubleArray(a.size) { a[it] / d }
    v[0] = 1.0
    var vv = 0.0
    for (x in v) vv += x * x
    val h = eye(a.size)
    for (i in a.indices) for (j in a.indices) h[i][j] -= (2 / vv) * v[i] * v[j]
    return h
}

fun qr(a0: Mat): Pair<Mat, Mat> {
    val m = a0.size
    val n = a0[0].size
    var a = a0
    var q = eye(m)
    for (i in 0 until n - (if (m == n) 1 else 0)) {
        val h = eye(m)
        val sub = makeHouseholder(DoubleArray(m - i) { a[i + it][i] })
        for (r in 0 until m - i) for (c in 0 until m - i) h[i + r][i + c] = sub[r][c]
        q = matmul(q, h)
        a = matmul(h, a)
    }
    return Pair(q, a)
}

fun lsqr(a: Mat, b: DoubleArray): DoubleArray {
    val (q, r) = qr(a)
    val n = r[0].size
    val qtb = DoubleArray(n) { i ->
        var s = 0.0
        for (k in q.indices) s += q[k][i] * b[k]
        s
    }
    val x = DoubleArray(n)
    for (i in n - 1 downTo 0) {
        var s = 0.0
        for (j in i + 1 until n) s += r[i][j] * x[j]
        x[i] = (qtb[i] - s) / r[i][i]
    }
    return x
}

fun polyfit(x: DoubleArray, y: DoubleArray, n: Int): DoubleArray {
    val a = zeros(x.size, n + 1)
    for (i in x.indices) {
        var p = 1.0
        for (j in 0..n) {
            a[i][j] = p
            p *= x[i]
        }
    }
    return lsqr(a, y)
}

// Python repr of round(x, 6); -0.0 shows as 0.0
fun fmt(x: Double): String {
    var s = BigDecimal(x).setScale(6, RoundingMode.HALF_EVEN).toPlainString()
    while (s.endsWith("0") && !s.endsWith(".0")) s = s.dropLast(1)
    return if (s == "-0.0") "0.0" else s
}

fun show(m: Mat) {
    for (row in m) println("[" + row.joinToString(" ") { fmt(it) } + "]")
}

fun main() {
    System.setOut(PrintStream(System.out, true, "UTF-8"))
    val a = arrayOf(
        doubleArrayOf(12.0, -51.0, 4.0),
        doubleArrayOf(6.0, 167.0, -68.0),
        doubleArrayOf(-4.0, 24.0, -41.0),
    )
    val (q, r) = qr(a)
    println("q:")
    show(q)
    println("r:")
    show(r)

    val x = doubleArrayOf(0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0)
    val y = doubleArrayOf(1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0)
    println("\npolyfit:")
    show(arrayOf(polyfit(x, y, 2)))
}
