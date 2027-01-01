// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.

fun interpolationSearch(a: LongArray, value: Long): Int {
    var low = 0
    var high = a.size - 1
    while (low <= high && value >= a[low] && value <= a[high]) {
        if (a[low] == a[high]) return low // value lies between two equal numbers, so it is that number
        val index = low + ((high - low).toDouble() / (a[high] - a[low]) * (value - a[low])).toInt()
        if (a[index] == value) return index
        if (a[index] < value) low = index + 1
        else high = index - 1
    }
    return -1
}

fun show(a: LongArray, value: Long) {
    val index = interpolationSearch(a, value)
    println(if (index >= 0) "$value: index $index" else "$value: not in the list")
}

fun main() {
    val numbers = longArrayOf(1, 2, 3, 4, 5, 6, 7, 8)
    println(numbers.contentToString())
    for (value in longArrayOf(6, 1, 8, 0, 9)) show(numbers, value)

    val primes = longArrayOf(2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31)
    println(primes.contentToString())
    for (value in longArrayOf(2, 3, 13, 29, 31, 1, 12, 40)) show(primes, value)

    val single = longArrayOf(4)
    println(single.contentToString())
    show(single, 4)
}
