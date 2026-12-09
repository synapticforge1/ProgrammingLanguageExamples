import kotlin.math.E

fun main() {
    var e0 = 0.0
    var e = 2.0
    var n = 0
    var fact = 1L
    while (e - e0 > 1e-15) {
        e0 = e
        n += 1
        fact *= 2 * n * (2 * n + 1)
        e += (2.0 * n + 2) / fact
    }
    println("Computed e = $e")
    println("Real e = $E")
    println("Error = ${E - e}")
    println("Number of iterations = $n")
}