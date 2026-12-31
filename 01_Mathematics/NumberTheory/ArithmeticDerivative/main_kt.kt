// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fun primeFactors(n0: Long): MutableList<Long> {
    var n = n0
    val factors = mutableListOf<Long>()
    if (n < 2) return factors
    val inc = intArrayOf(4, 2, 4, 2, 4, 6, 2, 6)
    while (n % 2 == 0L) {
        factors.add(2)
        n /= 2
    }
    while (n % 3 == 0L) {
        factors.add(3)
        n /= 3
    }
    while (n % 5 == 0L) {
        factors.add(5)
        n /= 5
    }
    var k = 7L
    var i = 0
    while (k * k <= n) {
        if (n % k == 0L) {
            factors.add(k)
            n /= k
        } else {
            k += inc[i]
            i = (i + 1) % 8
        }
    }
    if (n > 1) factors.add(n)
    return factors
}

fun D(n: Double): Double {
    if (n < 0) return -D(-n)
    if (n < 2) return 0.0
    val factors: MutableList<Long>
    if (n < 1e19) {
        factors = primeFactors(n.toLong())
    } else {
        val g = (n / 100).toLong()
        factors = primeFactors(g)
        factors.addAll(listOf(2L, 2L, 5L, 5L))
    }
    val length = factors.size
    if (length == 1) return 1.0
    if (length == 2) return (factors[0] + factors[1]).toDouble()
    val d = n / factors[0].toDouble()
    return D(d) * factors[0].toDouble() + d
}

fun main() {
    val ad = LongArray(200)
    for (n in -99..100) {
        ad[n + 99] = D(n.toDouble()).toLong()
    }
    for (n in 0 until 200) {
        print(ad[n].toString().padStart(4) + " ")
        if ((n + 1) % 10 == 0) println()
    }
    println()
    var pow = 1.0
    for (m in 1..20) {
        pow *= 10
        println("D(10^" + m.toString().padStart(2) + ") / 7 = " + "%.0f".format(D(pow) / 7))
    }
}
