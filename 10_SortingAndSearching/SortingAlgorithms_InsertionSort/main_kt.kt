// Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun insertionSort(array: IntArray) {
    for (index in 1 until array.size) {
        val value = array[index]
        var subIndex = index - 1
        while (subIndex >= 0 && array[subIndex] > value) {
            array[subIndex + 1] = array[subIndex]
            subIndex--
        }
        array[subIndex + 1] = value
    }
}

fun main() {
    val numbers = intArrayOf(4, 65, 2, -31, 0, 99, 2, 83, 782, 1)

    fun printArray(array: IntArray) = println(array.joinToString(" "))

    printArray(numbers)
    insertionSort(numbers)
    printArray(numbers)
}
