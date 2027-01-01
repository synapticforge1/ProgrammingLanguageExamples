// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
import java.util.Locale
import kotlin.math.abs

// n rows of n + 1 numbers.
class Equations(val n: Int) {
    val rows = Array(n) { DoubleArray(n + 1) }

    // Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
    init {
        var seed = 1L
        for (row in rows) {
            var total = 0L
            for (j in 0..<n) {
                seed = seed * 48271 % 2147483647
                val number = seed % 2001 - 1000
                row[j] = number.toDouble()
                total += number * (j % 10 + 1)
            }
            row[n] = total.toDouble()
        }
    }

    // Swaps the row with the largest number in column k with row k. This keeps rounding errors small.
    fun pivot(k: Int) {
        var best = k
        for (i in k + 1..<n) if (abs(rows[i][k]) > abs(rows[best][k])) best = i
        rows[k] = rows[best].also { rows[best] = rows[k] }
    }

    // Finds the answers from the last one to the first.
    fun answers(): DoubleArray {
        val x = DoubleArray(n)
        for (i in n - 1 downTo 0) {
            val row = rows[i]
            var rest = row[n]
            for (j in i + 1..<n) rest -= row[j] * x[j]
            x[i] = rest / row[i]
        }
        return x
    }
}

// row -= factor * top, for the columns from..to-1. The JVM turns this loop into vector instructions.
fun subtract(row: DoubleArray, top: DoubleArray, factor: Double, from: Int, to: Int) {
    for (j in from..<to) row[j] -= factor * top[j]
}

// Clears one column at a time.
fun rowByRow(e: Equations) {
    for (k in 0..<e.n) {
        e.pivot(k)
        val top = e.rows[k]
        for (i in k + 1..<e.n) {
            val row = e.rows[i]
            subtract(row, top, row[k] / top[k], k + 1, e.n + 1)
        }
    }
}

// Takes four rows from one, each times its factor, which stands in the columns from `first` on. In a loop over eight rows at
// once, the JVM did not use vector instructions as well, and took 1.5 times as long.
fun subtractFour(row: DoubleArray, rows: Array<DoubleArray>, first: Int, from: Int) {
    val t0 = rows[first]
    val t1 = rows[first + 1]
    val t2 = rows[first + 2]
    val t3 = rows[first + 3]
    val f0 = row[first]
    val f1 = row[first + 1]
    val f2 = row[first + 2]
    val f3 = row[first + 3]
    for (j in from..<row.size) row[j] = row[j] - f0 * t0[j] - f1 * t1[j] - f2 * t2[j] - f3 * t3[j]
}

// Clears eight columns at a time.
fun eightColumns(e: Equations) {
    val n = e.n
    val rows = e.rows
    for (first in 0..<n step 8) {
        val last = minOf(first + 8, n)
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for (k in first..<last) {
            e.pivot(k)
            val top = rows[k]
            for (i in k + 1..<n) {
                val row = rows[i]
                val factor = row[k] / top[k]
                row[k] = factor
                for (j in k + 1..<last) row[j] -= factor * top[j]
            }
        }
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for (i in first + 1..<last) {
            for (k in first..<i) subtract(rows[i], rows[k], rows[i][k], last, n + 1)
        }
        for (i in last..<n) {
            subtractFour(rows[i], rows, first, last)
            subtractFour(rows[i], rows, first + 4, last)
        }
    }
}

fun report(name: String, n: Int, eliminate: (Equations) -> Unit) {
    val e = Equations(n)
    val start = System.nanoTime()
    eliminate(e)
    val x = e.answers()
    val ms = (System.nanoTime() - start) / 1e6
    val worst = x.indices.maxOf { abs(x[it] - (it % 10 + 1)) }
    val verdict = if (worst < 1e-9) "below" else "NOT below"
    println(
        "%s, %d equations: sum of the answers = %.6f, largest error %s 0.000000001"
            .format(Locale.ROOT, name, n, x.sum(), verdict)
    )
    System.err.println("%s, %d equations: %.3f ms".format(Locale.ROOT, name, n, ms))
}

fun main() {
    report("Row by row", 500, ::rowByRow)
    report("Fastest form", 500, ::eightColumns)
}
