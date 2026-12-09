fun cartesianProduct(lists: List<List<Int>>): List<List<Int>> {
    var res = mutableListOf<List<Int>>()
    val listIter = lists.iterator()
    if (listIter.hasNext()) {
        val firstList = listIter.next()
        for (i in firstList) {
            res.add(listOf(i))
        }
    }
    for (l in listIter) {
        val tmp = mutableListOf<List<Int>>()
        for (r in res) {
            for (el in l) {
                val tmpEl = r.toMutableList()
                tmpEl.add(el)
                tmp.add(tmpEl)
            }
        }
        res = tmp
    }
    return res
}

fun main() {
    val cases = listOf(
        listOf(listOf(1, 2), listOf(3, 4)),
        listOf(listOf(3, 4), listOf(1, 2)),
        listOf(listOf(1, 2), listOf()),
        listOf(listOf(), listOf(1, 2)),
        listOf(listOf(1776, 1789), listOf(7, 12), listOf(4, 14, 23), listOf(0, 1)),
        listOf(listOf(1, 2, 3), listOf(30), listOf(500, 100)),
        listOf(listOf(1, 2, 3), listOf(), listOf(500, 100))
    )
    for (case in cases) {
        println(
            "${case.joinToString(" × ") { it.toString() }}\n${cartesianProduct(case)}\n"
        )
    }
}


