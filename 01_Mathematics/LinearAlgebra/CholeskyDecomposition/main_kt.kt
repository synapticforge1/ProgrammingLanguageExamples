// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and the output format of main_py.py. See ATTRIBUTION.md.
import java.util.Locale

fun cholesky(a: DoubleArray): DoubleArray {
    val n = Math.sqrt(a.size.toDouble()).toInt()
    val l = DoubleArray(a.size) 
    var s: Double
    for (i in 0 until n) 
        for (j in 0 .. i) {
            s = 0.0
            for (k in 0 until j) s += l[i * n + k] * l[j * n + k]
            l[i * n + j] = when {
                (i == j) -> Math.sqrt(a[i * n + i] - s)
                else     -> 1.0 / l[j * n + j] * (a[i * n + j] - s)
            }
        }
    return l
}

fun showMatrix(a: DoubleArray) {
    val n = Math.sqrt(a.size.toDouble()).toInt()
    for (i in 0 until n) {
        for (j in 0 until n) {
            if (j > 0) print(", ")
            print("%9.5f".format(Locale.ROOT, a[i * n + j]))
        }
        println()
    }
} 

fun main(args: Array<String>) {
    System.setOut(java.io.PrintStream(System.out, false, "UTF-8"))
    val m1 = doubleArrayOf(25.0, 15.0, -5.0,
                           15.0, 18.0,  0.0,
                           -5.0,  0.0, 11.0)
    val c1 = cholesky(m1)
    println("Test 1: ")
    showMatrix(m1)
    println()
    println("Lower Cholesky 1: ")
    showMatrix(c1)
    println()
    val m2 = doubleArrayOf(18.0, 22.0,  54.0,  42.0,
                           22.0, 70.0,  86.0,  62.0,
                           54.0, 86.0, 174.0, 134.0,
                           42.0, 62.0, 134.0, 106.0)
    val c2 = cholesky(m2)
    println("Test 2: ")
    showMatrix(m2)
    println()
    println("Lower Cholesky 2: ")
    showMatrix(c2) 
    System.out.flush()
}
