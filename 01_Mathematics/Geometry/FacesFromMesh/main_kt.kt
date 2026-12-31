// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Transliterated from main_ts.ts (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fun rotationEqual(a: List<Int>, b: List<Int>): Boolean {
    val n = a.size
    for (r in 0 until n) {
        if ((0 until n).all { a[(r + it) % n] == b[it] }) return true
    }
    return false
}

/** Checks if two perimeters are equal by rotation or reflection. */
fun perimEqual(p1: List<Int>, p2: List<Int>): Boolean {
    if (p1.size != p2.size) return false
    if (p1.toSet() != p2.toSet()) return false
    if (rotationEqual(p1, p2)) return true
    return rotationEqual(p1, p2.reversed())
}

fun sortedEdges(e: List<Pair<Int, Int>>): List<Pair<Int, Int>> =
    e.sortedWith(compareBy({ it.first }, { it.second }))

/** Converts a collection of edges into an ordered perimeter sequence; null when the format is invalid. */
fun edgeToPeriphery(e: List<Pair<Int, Int>>): List<Int>? {
    val edges = sortedEdges(e).toMutableList()
    if (edges.isEmpty()) return emptyList()
    val first = edges.removeAt(0)
    val p = mutableListOf(first.first, first.second)
    var last = first.second
    while (edges.isNotEmpty()) {
        var found = false
        for (n in edges.indices) {
            val (i, j) = edges[n]
            if (i == last) {
                p.add(j)
                last = j
                edges.removeAt(n)
                found = true
                break
            } else if (j == last) {
                p.add(i)
                last = i
                edges.removeAt(n)
                found = true
                break
            }
        }
        if (!found) return null
    }
    p.removeAt(p.size - 1)
    return p
}

fun main() {
    println("Perimeter format equality checks:")
    val eqChecks = listOf(
        Triple("Q R", listOf(8, 1, 3), listOf(1, 3, 8)),
        Triple("U V", listOf(18, 8, 14, 10, 12, 17, 19), listOf(8, 14, 10, 12, 17, 19, 18)),
    )
    for ((names, p1, p2) in eqChecks) {
        val eq = if (perimEqual(p1, p2)) "==" else "!="
        println("  ${names[0]} $eq ${names[2]}")
    }

    println("\nEdge to perimeter format translations:")
    val edgeD = listOf(
        "E" to listOf(1 to 11, 7 to 11, 1 to 7),
        "F" to listOf(11 to 23, 1 to 17, 17 to 23, 1 to 11),
        "G" to listOf(8 to 14, 17 to 19, 10 to 12, 10 to 14, 12 to 17, 8 to 18, 18 to 19),
        "H" to listOf(1 to 3, 9 to 11, 3 to 11, 1 to 11),
    )
    for ((name, edges) in edgeD) {
        val result = edgeToPeriphery(edges)
        val shown = sortedEdges(edges).joinToString(", ") { "(${it.first}, ${it.second})" }
        println("  $name: {$shown}\n     -> ${result?.toString() ?: ">>>Error! Invalid edge format<<<"}")
    }
}
