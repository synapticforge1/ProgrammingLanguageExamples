// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (the Rosetta Code Kotlin solution is a divide-and-conquer search over fixed sample points, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
import java.io.PrintStream
import java.util.Locale
import kotlin.math.sqrt

class XY(val x: Double, val y: Double) {
    var key: Long = 0
}

fun distance(p1: XY, p2: XY): Double {
    val dx = p2.x - p1.x
    val dy = p2.y - p1.y
    return sqrt(dx * dx + dy * dy)
}

fun closestPair(input: List<XY>): Pair<XY, XY>? {
    require(input.size >= 2) { "2 points required" }
    var s: List<XY> = input
    val scale = 100.0
    var dxi = 0.0
    var j = 1L
    while (true) {
        val rp = (j % s.size).toInt()
        val xi = s[rp]
        dxi = 2 * scale
        for (p in s.indices) {
            if (p != rp) {
                val dq = distance(xi, s[p])
                if (dq < dxi) dxi = dq
            }
        }
        val invB = 3 / dxi
        val mx = (scale * invB).toLong() + 1
        val hm = HashMap<Long, Int>()
        for (p in s) {
            val key = (p.x * invB).toLong() * mx + (p.y * invB).toLong()
            p.key = key
            hm[key] = (hm[key] ?: 0) + 1
        }
        val s2 = ArrayList<XY>()
        val nx = longArrayOf(-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1)
        for (p in s) {
            var nn = 0
            for (ofs in nx) {
                nn += hm[p.key + ofs] ?: 0
                if (nn > 1) {
                    s2.add(p)
                    break
                }
            }
        }
        if (s2.isEmpty()) break
        s = s2
        j++
    }
    val invB2 = 1 / dxi
    val mx2 = (scale * invB2).toLong() + 1
    val hm2 = HashMap<Long, MutableList<Int>>()
    for (i in s.indices) {
        val p = s[i]
        val key = (p.x * invB2).toLong() * mx2 + (p.y * invB2).toLong()
        p.key = key
        hm2.getOrPut(key) { ArrayList() }.add(i)
    }
    var min = scale * 2
    var best: Pair<XY, XY>? = null
    val nx2 = longArrayOf(-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1)
    for (ip in s.indices) {
        val p = s[ip]
        for (ofs in nx2) {
            val cell = hm2[p.key + ofs] ?: continue
            for (iq in cell) {
                if (ip != iq) {
                    val d1 = distance(p, s[iq])
                    if (d1 < min) {
                        min = d1
                        best = Pair(p, s[iq])
                    }
                }
            }
        }
    }
    return best
}

var state = 1L

fun coord(): Double {
    state = state * 48271 % 2147483647
    return (state % 100000000).toDouble() / 1e6
}

fun main() {
    val out = PrintStream(System.out, false, "UTF-8")
    val n = 20000
    val points = ArrayList<XY>()
    for (i in 0 until n) {
        val x = coord()
        val y = coord()
        points.add(XY(x, y))
    }
    val r = closestPair(points)
    if (r != null) {
        val (p1, p2) = r
        out.println(String.format(Locale.ROOT, "Point 1: {X: %.6f, Y: %.6f}", p1.x, p1.y))
        out.println(String.format(Locale.ROOT, "Point 2: {X: %.6f, Y: %.6f}", p2.x, p2.y))
        out.println(String.format(Locale.ROOT, "Distance: %.10f", distance(p1, p2)))
    }
    out.flush()
}
