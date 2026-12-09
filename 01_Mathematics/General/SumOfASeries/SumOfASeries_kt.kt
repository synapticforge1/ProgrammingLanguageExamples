fun invSqr(n: Double): Double {
    return 1 / (n * n)
}

fun main() {
    val start = 1
    val end = 1000
    var sum = 0.0
    for (i in start..end) {
        sum += invSqr(i.toDouble())
    }
    println("%.14f".format(sum))
}