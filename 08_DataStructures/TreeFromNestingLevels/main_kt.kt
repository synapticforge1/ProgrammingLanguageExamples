// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format().

// Python's to_tree: returns the index reached and the list built.
fun toTree(x: List<Int>, start: Int, depth: Int): Pair<Int, List<Any>> {
    var index = start
    val soFar = mutableListOf<Any>()
    while (index < x.size) {
        val thisOne = x[index]
        if (thisOne == depth) {
            soFar.add(thisOne)
        } else if (thisOne > depth) {
            val (i, deeper) = toTree(x, index, depth + 1)
            index = i
            soFar.add(deeper)
        } else {
            index -= 1
            break
        }
        index += 1
    }
    return Pair(index, soFar)
}

fun repr(n: Any): String =
    if (n is Int) n.toString() else (n as List<*>).joinToString(", ", "[", "]") { repr(it!!) }

// pprint's _format with width 9
fun format(n: Any, indent: Int, allow: Int): String {
    val r = repr(n)
    if (n !is List<*> || n.isEmpty() || r.length <= 9 - indent - allow) return r
    val items = n.mapIndexed { i, e -> format(e!!, indent + 1, if (i == n.size - 1) allow + 1 else 1) }
    return items.joinToString(",\n" + " ".repeat(indent + 1), "[", "]")
}

fun main() {
    val exercises = listOf(
        listOf(),
        listOf(1, 2, 4),
        listOf(3, 1, 3, 1),
        listOf(1, 2, 3, 1),
        listOf(3, 2, 1, 3),
        listOf(3, 3, 3, 1, 1, 3, 3, 3),
    )
    for (flat in exercises) {
        val nest = toTree(flat, 0, 1).second
        println("${repr(flat)} NESTS TO: ${repr(nest)}")
        println(" OR ${format(nest, 0, 0).replace("\n", "\n    ")}\n")
    }
}
