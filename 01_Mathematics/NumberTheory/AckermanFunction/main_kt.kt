// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
tailrec fun A(m: Long, n: Long): Long {
    require(m >= 0L) { "m must not be negative" }
    require(n >= 0L) { "n must not be negative" }
    if (m == 0L) {
        return n + 1L
    }
    if (n == 0L) {
        return A(m - 1L, 1L)
    }
    return A(m - 1L, A(m, n - 1L))
}

fun main() {
    for (m in 0L..4L) {
        for (n in 0L until 5L - m) {
            println("A($m, $n) = ${A(m, n)}")
        }
    }
}
