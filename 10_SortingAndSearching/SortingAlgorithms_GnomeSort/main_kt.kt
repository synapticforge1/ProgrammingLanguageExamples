// Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun <T: Comparable<T>> gnomeSort(a: Array<T>, ascending: Boolean = true) {
    var i = 1
    var j = 2
    while (i < a.size)
        if (ascending && (a[i - 1] <= a[i]) ||
           !ascending && (a[i - 1] >= a[i]))
            i = j++
        else {
            val temp = a[i - 1]
            a[i - 1] = a[i]
            a[i--] = temp
            if (i == 0) i = j++
        }
}

fun main() {
    val array = arrayOf(4, 65, 2, -31, 0, 99, 2, 83, 782, 1)
    println(array.joinToString(" "))
    gnomeSort(array)
    println(array.joinToString(" "))
}
