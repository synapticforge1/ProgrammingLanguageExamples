// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
fun binarySearch(lys: LongArray, value: Long): Int {
    var first = 0
    var last = lys.size - 1
    var index = -1
    while (first <= last && index == -1) {
        val mid = (first + last) / 2
        if (lys[mid] == value) index = mid
        else if (value < lys[mid]) last = mid - 1
        else first = mid + 1
    }
    return index
}

fun exponentialSearch(lys: LongArray, value: Long): Int {
    if (lys[0] == value) return 0
    var index = 1
    while (index < lys.size && lys[index] <= value) index *= 2
    return binarySearch(lys.copyOf(minOf(index, lys.size)), value)
}

fun show(lys: LongArray, value: Long) {
    val index = exponentialSearch(lys, value)
    println(if (index >= 0) "$value: index $index" else "$value: not in the list")
}

fun main() {
    val numbers = longArrayOf(1, 2, 3, 4, 5, 6, 7, 8)
    println(numbers.contentToString())
    for (value in longArrayOf(3, 1, 8, 0, 9)) show(numbers, value)

    val primes = longArrayOf(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31)
    println(primes.contentToString())
    for (value in longArrayOf(2, 3, 13, 29, 31, 1, 12, 40)) show(primes, value)
}
