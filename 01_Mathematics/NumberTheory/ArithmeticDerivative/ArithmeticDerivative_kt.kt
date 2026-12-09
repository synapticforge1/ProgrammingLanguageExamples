import kotlin.math.sqrt

typealias u64 = ULong

fun primeFactors(n: u64, factors: MutableList<u64>) {
    if (n < 2u) return
    var tempN = n
    val inc = arrayOf(4u, 2u, 4u, 2u, 4u, 6u, 2u, 6u)
    while (tempN % 2u == 0uL) {
        factors.add(2u)
        tempN /= 2u
    }
    while (tempN % 3u == 0uL) {
        factors.add(3u)
        tempN /= 3u
    }
    while (tempN % 5u == 0uL) {
        factors.add(5u)
        tempN /= 5u
    }
    var k = 7uL
    var i = 0
    while (k * k <= tempN) {
        if (tempN % k == 0uL) {
            factors.add(k)
            tempN /= k
        } else {
            k += inc[i]
            i = (i + 1) % 8
        }
    }
    if (tempN > 1u) {
        factors.add(tempN)
    }
}

fun D(n: Double): Double {
    if (n < 0) return -D(-n)
    if (n < 2) return 0.0
    val factors = mutableListOf<u64>()
    val g: u64
    if (n < 1e19) {
        primeFactors(n.toULong(), factors)
    } else {
        g = (n / 100).toULong()
        primeFactors(g, factors)
        factors.add(2u)
        factors.add(2u)
        factors.add(5u)
        factors.add(5u)
    }
    val length = factors.size
    if (length == 1) return 1.0
    if (length == 2) return (factors[0] + factors[1]).toDouble()
    val d = n / factors[0].toDouble()
    return D(d) * factors[0].toDouble() + d
}

fun main() {
    val ad = Array(200) { 0uL }
    var pow: Double
    for (n in -99..100) {
        ad[n + 99] = D(n.toDouble()).toInt().toULong()
    }
    for ((index, value) in ad.withIndex()) {
        print("%4d ".format(value))
        if ((index + 1) % 10 == 0) println()
    }
    println()
    pow = 1.0
    for (m in 1..20) {
        pow *= 10
        println("D(10^%-2d) / 7 = %.0f".format(m, D(pow) / 7))
    }
}


