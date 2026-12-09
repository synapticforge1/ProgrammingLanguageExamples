import kotlin.math.pow

fun calc(fun: (Int) -> Pair<Int, Int>, n: Int): Double {
    var temp = 0.0
    for (ni in n downTo 0) {
        val (a, b) = fun(ni)
        temp = b / (a + temp)
    }
    return fun(0).first + temp
}

fun fsqrt2(n: Int): Pair<Int, Int> {
    return if (n > 0) 2 to 1 else 1 to 1
}

fun fnapier(n: Int): Pair<Int, Int> {
    return if (n > 0) n to if (n > 1) n - 1 else 1 else 2 to 1
}

fun fpi(n: Int): Pair<Int, Int> {
    return if (n > 0) 6 to (2 * n - 1).toDouble().pow(2.0).toInt() else 3 to 1
}

fun main() {
    println(calc(::fsqrt2, 200))
    println(calc(::fnapier, 200))
    println(calc(::fpi, 200))
}