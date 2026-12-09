// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (Kotlin 2.x: max() is non-null). See ATTRIBUTION.md.
import kotlin.concurrent.thread

fun sleepSort(list: List<Int>, interval: Long) {
    for (i in list) {
        thread {
            Thread.sleep(i * interval)
            print("$i ")
        }
    }
    thread { // print a new line after displaying sorted list
        Thread.sleep((1 + list.max()) * interval)
        println()
    }
}

fun main() {
   val list = listOf(3, 1, 4, 1, 5, 9, 2, 6)
   println(list.joinToString(" "))
   sleepSort(list, 50)
}
