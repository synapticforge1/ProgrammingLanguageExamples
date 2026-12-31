// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (the Rosetta Code Kotlin solution draws its own anti-aliased image with floating-point distances and its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
import java.io.File

const val W = 60
const val H = 60
const val N = 12
var state = 1L

fun nextValue(limit: Int): Int {
    state = state * 48271L % 2147483647L
    return (state % limit).toInt()
}

fun main() {
    val nx = IntArray(N)
    val ny = IntArray(N)
    val nr = IntArray(N)
    val ng = IntArray(N)
    val nb = IntArray(N)
    for (i in 0 until N) {
        nx[i] = nextValue(W)
        ny[i] = nextValue(H)
        nr[i] = nextValue(256)
        ng[i] = nextValue(256)
        nb[i] = nextValue(256)
    }
    val sb = StringBuilder("P3\n$W $H\n255\n")
    for (y in 0 until H) {
        for (x in 0 until W) {
            var dmin = (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y)
            var j = 0
            for (i in 1 until N) {
                val d = (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y)
                if (d < dmin) {
                    dmin = d
                    j = i
                }
            }
            if (x > 0) sb.append(' ')
            sb.append("${nr[j]} ${ng[j]} ${nb[j]}")
        }
        sb.append('\n')
    }
    File("voronoi.ppm").writeBytes(sb.toString().toByteArray(Charsets.UTF_8))
    println("Wrote voronoi.ppm with $N sites")
}
