// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun <T> swap(array: Array<T>, i: Int, j: Int) {
    val temp = array[i]
    array[i] = array[j]
    array[j] = temp
}

fun <T> cocktailSort(array: Array<T>) where T : Comparable<T> {
    var begin = 0
    var end = array.size
    if (end == 0) {
        return
    }
    --end
    while (begin < end) {
        var newBegin = end
        var newEnd = begin
        for (i in begin until end) {
            val c1 = array[i]
            val c2 = array[i + 1]
            if (c1 > c2) {
                swap(array, i, i + 1)
                newEnd = i
            }
        }
        end = newEnd
        for (i in end downTo begin + 1) {
            val c1 = array[i - 1]
            val c2 = array[i]
            if (c1 > c2) {
                swap(array, i, i - 1)
                newBegin = i
            }
        }
        begin = newBegin
    }
}

fun sortArray(a: IntArray) {
    val boxed: Array<Int> = a.toList().toTypedArray()
    cocktailSort(boxed)
    for (i in a.indices) a[i] = boxed[i]
}

fun main() {
    val a = intArrayOf(7, 6, 5, 9, 8, 4, 3, 1, 2, 0)
    println(a.joinToString(" "))
    sortArray(a)
    println(a.joinToString(" "))
}
