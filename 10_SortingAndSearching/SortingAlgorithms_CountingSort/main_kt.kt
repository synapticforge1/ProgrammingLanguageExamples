// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun countingSort(array: IntArray) {
    if (array.isEmpty()) return
    val min = array.min()
    val max = array.max()
    val count = IntArray(max - min + 1)  // all elements zero by default
    for (number in array) count[number - min]++
    var z = 0
    for (i in min..max)
        while (count[i - min] > 0) {
            array[z++] = i
            count[i - min]--
        }
}

fun sortArray(a: IntArray) = countingSort(a)

fun main() {
    val a = intArrayOf(4, 65, 2, -31, 0, 99, 2, 83, 782, 1)
    println(a.joinToString(" "))
    sortArray(a)
    println(a.joinToString(" "))
}
