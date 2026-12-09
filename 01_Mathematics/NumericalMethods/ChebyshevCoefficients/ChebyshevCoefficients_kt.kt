import kotlin.math.*

fun testFunc(x: Double): Double {
    return cos(x)
}

fun mapper(x: Double, minX: Double, maxX: Double, minTo: Double, maxTo: Double): Double {
    return (x - minX) / (maxX - minX) * (maxTo - minTo) + minTo
}

fun chebCoef(func: (Double) -> Double, n: Int, min: Double, max: Double): DoubleArray {
    val coef = DoubleArray(n) { 0.0 }
    for (i in 0 until n) {
        val f = func(mapper(cos(PI * (i + 0.5) / n), -1.0, 1.0, min, max)) * 2 / n
        for (j in 0 until n) {
            coef[j] += f * cos(PI * j * (i + 0.5) / n)
        }
    }
    return coef
}

fun chebApprox(x: Double, n: Int, min: Double, max: Double, coef: DoubleArray): Double {
    var a = 1.0
    var b = mapper(x, min, max, -1.0, 1.0)
    var c: Double
    var res = coef[0] / 2 + coef[1] * b
    val x2 = 2 * b
    var i = 2
    while (i < n) {
        c = x2 * b - a
        res += coef[i] * c
        a = b
        b = c
        i++
    }
    return res
}

fun main() {
    val N = 10
    val min = 0.0
    val max = 1.0
    val c = chebCoef(::testFunc, N, min, max)
    println("Coefficients:")
    for (i in c.indices) {
        println("\t${c[i]}")
    }
    println("\n\nApproximation:\n\t x \t func(x) \t approx \t diff")
    for (i in 0 until 20) {
        val x = mapper(i.toDouble(), 0.0, 20.0, min, max)
        val f = testFunc(x)
        val approx = chebApprox(x, N, min, max, c)
        println("\t${"%.3f".format(x)} \t${"%.10f".format(f)} \t${"%.10f".format(approx)} \t${"%.2e".format(approx - f)}")
    }
}