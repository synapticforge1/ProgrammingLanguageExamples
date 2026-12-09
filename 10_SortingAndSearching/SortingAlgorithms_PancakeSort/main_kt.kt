// Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun pancakeSort(a: IntArray) {
    /** Returns the index of the highest number in the range 0 until n. */
    fun indexOfMax(n: Int): Int = (0 until n).maxByOrNull{ a[it] }!!

    /** Flips the elements in the range 0 .. n. */
    fun flip(index: Int) {
        a.reverse(0, index + 1)
    }

    for (n in a.size downTo 2) {  // successively reduce size of array by 1
        val index = indexOfMax(n) // find index of largest
        if (index != n - 1) {     // if it's not already at the end
            if (index > 0) {      // if it's not already at the beginning
                flip(index)       // move largest to beginning
            }
            flip(n - 1)           // move largest to end
        }
    }
}

fun main() {
    val a = intArrayOf(4, 65, 2, -31, 0, 99, 2, 83, 782, 1)
    println(a.joinToString(" "))
    pancakeSort(a)
    println(a.joinToString(" "))
}
