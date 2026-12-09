fun perm(n: Double, k: Double): Double {
    var result = 1.0
    var i = 0.0
    while (i < k) {
        result *= n - i
        i += 1.0
    }
    return result
}

fun comb(n: Double, k: Double): Double {
    return perm(n, k) / perm(k, k)
}

fun main() {
    val P = 12.0
    val C = 60.0
    var j = 1.0
    var k = 10.0
    while (j < P) {
        println("P($P,$j) = ${kotlin.math.floor(perm(P, j))}")
        j += 1.0
    }
    while (k < C) {
        println("C($C,$k) = ${kotlin.math.floor(comb(C, k))}")
        k += 10.0
    }
}