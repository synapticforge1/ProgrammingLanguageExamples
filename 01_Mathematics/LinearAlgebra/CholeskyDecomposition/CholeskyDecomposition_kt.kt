import kotlin.math.sqrt

fun main() {
    val test1 = arrayOf(
        doubleArrayOf(25.0, 15.0, -5.0),
        doubleArrayOf(15.0, 18.0, 0.0),
        doubleArrayOf(-5.0, 0.0, 11.0)
    )
    val test2 = arrayOf(
        doubleArrayOf(18.0, 22.0, 54.0, 42.0),
        doubleArrayOf(22.0, 70.0, 86.0, 62.0),
        doubleArrayOf(54.0, 86.0, 174.0, 134.0),
        doubleArrayOf(42.0, 62.0, 134.0, 106.0)
    )
    val chol1 = cholesky(test1)
    val chol2 = cholesky(test2)
    println("Test 1: ")
    printMatrix(test1)
    println()
    println("Lower Cholesky 1: ")
    printMatrix(chol1)
    println()
    println("Test 2: ")
    printMatrix(test2)
    println()
    println("Lower Cholesky 2: ")
    printMatrix(chol2)
}

fun printMatrix(a: Array<DoubleArray>) {
    val n = sqrt(a.size.toDouble()).toInt()
    for (r in 0..n+1) {
        val s = a[r].joinToString(separator = ",") { it.format(5) }.padStart(9)
        println(s)
    }
}

fun Double.format(digits: Int) = "%.${digits}f".format(this)

fun cholesky(a: Array<DoubleArray>): Array<DoubleArray> {
    val n = sqrt(a.size.toDouble()).toInt()
    val ret = Array(n) { DoubleArray(n) }
    for (r in 0..n) {
        for (c in 0..r) {
            if (c == r) {
                var sum = 0.0
                for (j in 0 until c) {
                    sum += ret[c][j] * ret[c][j]
                }
                ret[c][c] = sqrt(a[c][c] - sum)
            } else {
                var sum = 0.0
                for (j in 0 until c)
                    sum += ret[r][j] * ret[c][j]
                ret[r][c] = 1.0 / ret[c][c] * (a[r][c] - sum)
            }
        }
    }
    return ret
}


