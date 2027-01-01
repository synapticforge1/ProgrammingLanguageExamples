// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
fun fibonacciSearch(lys: LongArray, value: Long): Int {
    var fibMMinus2 = 0
    var fibMMinus1 = 1
    var fibM = fibMMinus1 + fibMMinus2
    while (fibM < lys.size) {
        fibMMinus2 = fibMMinus1
        fibMMinus1 = fibM
        fibM = fibMMinus1 + fibMMinus2
    }
    var index = -1
    while (fibM > 1) {
        val i = minOf(index + fibMMinus2, lys.size - 1)
        if (lys[i] < value) {
            fibM = fibMMinus1
            fibMMinus1 = fibMMinus2
            fibMMinus2 = fibM - fibMMinus1
            index = i
        } else if (lys[i] > value) {
            fibM = fibMMinus2
            fibMMinus1 = fibMMinus1 - fibMMinus2
            fibMMinus2 = fibM - fibMMinus1
        } else {
            return i
        }
    }
    if (fibMMinus1 != 0 && index < lys.size - 1 && lys[index + 1] == value) return index + 1
    return -1
}

fun show(lys: LongArray, value: Long) {
    val index = fibonacciSearch(lys, value)
    println(if (index >= 0) "$value: index $index" else "$value: not in the list")
}

fun main() {
    val numbers = longArrayOf(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11)
    println(numbers.contentToString())
    for (value in longArrayOf(6, 1, 11, 0, 12)) show(numbers, value)

    val primes = longArrayOf(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31)
    println(primes.contentToString())
    for (value in longArrayOf(2, 3, 13, 29, 31, 1, 12, 40)) show(primes, value)
}
