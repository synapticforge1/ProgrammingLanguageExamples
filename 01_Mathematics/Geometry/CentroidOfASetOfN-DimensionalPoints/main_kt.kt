// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fun centroid(pts: List<List<Double>>): List<Double> {
    val n = pts.size
    val d = pts[0].size
    val ctr = MutableList(d) { 0.0 }
    for (j in 0 until d) {
        for (i in 0 until n) {
            ctr[j] += pts[i][j]
        }
        ctr[j] /= n
    }
    return ctr
}

// Kotlin's Double.toString is the shortest round-trip form with ".0" on a whole number, like Python's repr
fun braces(v: List<Double>): String = "{" + v.joinToString(", ") + "}"

fun main() {
    val sets = listOf(
        listOf(listOf(1.0), listOf(2.0), listOf(3.0)),
        listOf(listOf(8.0, 2.0), listOf(0.0, 0.0)),
        listOf(listOf(5.0, 5.0, 0.0), listOf(10.0, 10.0, 0.0)),
        listOf(listOf(1.0, 3.1, 6.5), listOf(-2.0, -5.0, 3.4), listOf(-7.0, -4.0, 9.0), listOf(2.0, 0.0, 3.0)),
        listOf(listOf(0.0, 0.0, 0.0, 0.0, 1.0), listOf(0.0, 0.0, 0.0, 1.0, 0.0), listOf(0.0, 0.0, 1.0, 0.0, 0.0), listOf(0.0, 1.0, 0.0, 0.0, 0.0)),
    )
    for (pts in sets) {
        println("{" + pts.joinToString(", ") { braces(it) } + "} => Centroid: " + braces(centroid(pts)))
    }
}
