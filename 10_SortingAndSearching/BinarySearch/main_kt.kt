// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun <T : Comparable<T>> Array<T>.iterativeBinarySearch(target: T): Int {
    var hi = size - 1
    var lo = 0
    while (hi >= lo) {
        val guess = lo + (hi - lo) / 2
        if (this[guess] > target) hi = guess - 1
        else if (this[guess] < target) lo = guess + 1
        else return guess
    }
    return -1
}

fun <T : Comparable<T>> Array<T>.recursiveBinarySearch(target: T, lo: Int, hi: Int): Int {
    if (hi < lo) return -1

    val guess = (hi + lo) / 2

    return if (this[guess] > target) recursiveBinarySearch(target, lo, guess - 1)
    else if (this[guess] < target) recursiveBinarySearch(target, guess + 1, hi)
    else guess
}

fun report(target: Int, r: Int) {
    println(if (r < 0) "$target is not found." else "$target is at index $r.")
}

fun main() {
    val a = arrayOf(-31, 0, 1, 2, 2, 4, 65, 83, 99, 782)
    report(2, a.iterativeBinarySearch(2))
    report(782, a.iterativeBinarySearch(782))
    report(5, a.recursiveBinarySearch(5, 0, a.size - 1))
    report(-31, a.recursiveBinarySearch(-31, 0, a.size - 1))
}
