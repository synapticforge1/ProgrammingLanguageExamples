// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun flattenList(nestList: List<Any>): List<Any> {
    val flatList = mutableListOf<Any>()

    fun flatten(list: List<Any>) {
        for (e in list) {
            if (e !is List<*>)
                flatList.add(e)
            else
                @Suppress("UNCHECKED_CAST")
                flatten(e as List<Any>)
        }
    }

    flatten(nestList)
    return flatList
}

operator fun List<Any>.times(other: List<Any>): List<List<Any>> {
    val prod = mutableListOf<List<Any>>()
    for (e in this) {
        for (f in other) {
            prod.add(listOf(e, f))
        }
    }
    return prod
}

fun nAryCartesianProduct(lists: List<List<Any>>): List<List<Any>> {
    require(lists.size >= 2)
    return lists.drop(2).fold(lists[0] * lists[1]) { cp, ls -> cp * ls }.map { flattenList(it) }
}

fun printNAryProduct(lists: List<List<Any>>) {
    println(lists.joinToString(" x "))
    println(nAryCartesianProduct(lists))
    println()
}

fun main() {
    printNAryProduct(listOf(listOf(1, 2), listOf(3, 4)))
    printNAryProduct(listOf(listOf(3, 4), listOf(1, 2)))
    printNAryProduct(listOf(listOf(1, 2), listOf()))
    printNAryProduct(listOf(listOf(), listOf(1, 2)))
    printNAryProduct(listOf(listOf(1776, 1789), listOf(7, 12), listOf(4, 14, 23), listOf(0, 1)))
    printNAryProduct(listOf(listOf(1, 2, 3), listOf(30), listOf(500, 100)))
    printNAryProduct(listOf(listOf(1, 2, 3), listOf<Int>(), listOf(500, 100)))
}
