// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (the Rosetta Code Kotlin solution draws to a window or uses its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
import java.io.File

fun main() {
    val px = ArrayList<Int>()
    val py = ArrayList<Int>()
    for (y in -15..15) for (x in -15..15) {
        val r2 = x * x + y * y
        if (r2 in 100..225) { px.add(x); py.add(y) }
    }

    val grid = Array(31) { IntArray(31) }
    var state = 1L
    repeat(100) {
        state = state * 48271L % 2147483647L
        val k = (state % px.size).toInt()
        grid[py[k] + 15][px[k] + 15] = 1
    }

    val sb = StringBuilder("P3\n31 31\n255\n")
    var count = 0
    for (row in grid) {
        sb.append(row.joinToString(" ") { if (it == 1) "255 0 255" else "0 0 0" }).append('\n')
        count += row.sum()
    }
    File("circle.ppm").writeText(sb.toString())
    println("Wrote circle.ppm with $count distinct points")
}
