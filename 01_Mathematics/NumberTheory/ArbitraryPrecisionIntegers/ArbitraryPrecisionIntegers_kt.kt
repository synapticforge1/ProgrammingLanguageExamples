import kotlin.math.pow

fun main() {
    val y = BigInteger.valueOf(5).pow(4.pow(3.pow(2)))
    val yStr = y.toString()
    println("5**4**3**2 = ${yStr.take(20)}...${yStr.takeLast(20)} and has ${yStr.length} digits")
}

fun Int.pow(exponent: Int): Int = toDouble().pow(exponent).toInt()


