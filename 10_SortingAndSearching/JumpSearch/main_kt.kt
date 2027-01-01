// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
import kotlin.math.min
import kotlin.math.sqrt

fun jumpSearch(a: LongArray, value: Long): Int {
    val length = a.size
    val jump = sqrt(length.toDouble()).toInt()
    var left = 0
    var right = 0
    while (left < length && a[left] <= value) {
        right = min(length - 1, left + jump)
        if (a[left] <= value && a[right] >= value) break
        left += jump
    }
    if (left >= length || a[left] > value) return -1
    right = min(length - 1, right)
    var i = left
    while (i <= right && a[i] <= value) {
        if (a[i] == value) return i
        i++
    }
    return -1
}

fun show(a: LongArray, value: Long) {
    val index = jumpSearch(a, value)
    println(if (index >= 0) "$value: index $index" else "$value: not in the list")
}

fun main() {
    val numbers = longArrayOf(1, 2, 3, 4, 5, 6, 7, 8, 9)
    println(numbers.contentToString())
    for (value in longArrayOf(5, 1, 9, 0, 10)) show(numbers, value)

    val primes = longArrayOf(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31)
    println(primes.contentToString())
    for (value in longArrayOf(2, 3, 13, 29, 31, 1, 12, 40)) show(primes, value)
}
