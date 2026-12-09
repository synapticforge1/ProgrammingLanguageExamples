// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun circleSort(array: IntArray, lo: Int, hi: Int, nSwaps: Int): Int {
    if (lo == hi) return nSwaps

    fun swap(array: IntArray, i: Int, j: Int) {
        val temp  = array[i]
        array[i]  = array[j]
        array[j]  = temp
    }

    var high  = hi
    var low   = lo
    val mid   = (hi - lo) / 2
    var swaps = nSwaps
    while (low < high) {
        if (array[low] > array[high]) {
            swap(array, low, high)
            swaps++
        }
        low++
        high--
    }
    if (low == high)
        if (array[low] > array[high + 1]) {
            swap(array, low, high + 1)
            swaps++
        }
    swaps = circleSort(array, lo, lo + mid, swaps)
    swaps = circleSort(array, lo + mid + 1, hi, swaps)
    return swaps
}

fun sortArray(a: IntArray) {
    while (circleSort(a, 0, a.size - 1, 0) != 0) ; // empty statement
}

fun main() {
    val a = intArrayOf(5, -1, 101, -4, 0, 1, 8, 6, 2, 3)
    println(a.joinToString(" "))
    sortArray(a)
    println(a.joinToString(" "))
}
