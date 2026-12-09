import kotlin.math.sqrt
import kotlin.math.pow
import kotlin.random.Random

data class XY(var x: Double, var y: Double, var key: Int = 0)

fun distance(p1: XY, p2: XY): Double {
    return sqrt((p2.x - p1.x).pow(2) + (p2.y - p1.y).pow(2))
}

fun closestPair(s: MutableList<XY>): Pair<XY, XY>? {
    if (s.size < 2) {
        throw IllegalArgumentException("2 points required")
    }
    var dxi = 0.0
    val scale = 100.0
    for (j in 1..s.size) {
        val rp = j % s.size
        val xi = s[rp]
        dxi = 2 * scale
        for (p in s.indices) {
            if (p != rp) {
                val dq = distance(xi, s[p])
                if (dq < dxi) {
                    dxi = dq
                }
            }
        }
        val invB = 3 / dxi
        val mx = (scale * invB).toInt() + 1
        val hm = mutableMapOf<Int, Int>()
        for (ip in s.indices) {
            val p = s[ip]
            val key = ((p.x * invB).toInt() * mx) + (p.y * invB).toInt()
            s[ip].key = key
            hm[key] = hm.getOrDefault(key, 0) + 1
        }
        val s2 = mutableListOf<XY>()
        val nx = arrayOf(-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1)
        for (i in s.indices) {
            val p = s[i]
            var nn = 0
            for (ofs in nx) {
                val key = p.key + ofs
                nn += hm.getOrDefault(key, 0)
                if (nn > 1) {
                    s2.add(s[i])
                    break
                }
            }
        }
        if (s2.isEmpty()) {
            break
        }
        s.clear()
        s.addAll(s2)
    }
    val invB2 = 1 / dxi
    val mx2 = (scale * invB2).toInt() + 1
    val hm2 = mutableMapOf<Int, MutableList<Int>>()
    for (i in s.indices) {
        val p = s[i]
        val key = ((p.x * invB2).toInt() * mx2) + (p.y * invB2).toInt()
        s[i].key = key
        hm2.getOrPut(key) { mutableListOf() }.add(i)
    }
    var minDist = scale * 2
    var p1: XY? = null
    var p2: XY? = null
    val nx2 = arrayOf(-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1)
    for (ip in s.indices) {
        val p = s[ip]
        for (ofs in nx2) {
            val key = p.key + ofs
            hm2[key]?.forEach { iq ->
                if (ip != iq) {
                    val d1 = distance(p, s[iq])
                    if (d1 < minDist) {
                        minDist = d1
                        p1 = p
                        p2 = s[iq]
                    }
                }
            }
        }
    }
    return if (p1 != null && p2 != null) Pair(p1, p2) else null
}

fun main() {
    val random = Random.Default
    val scale = 100.0
    val n = 1e6.toInt()
    val points = MutableList(n) { XY(random.nextDouble() * scale, random.nextDouble() * scale) }
    val result = closestPair(points)
    val p1 = result?.first
    val p2 = result?.second
    if (p1 != null && p2 != null) {
        println("Point 1: {X: ${p1.x}, Y: ${p1.y}}")
        println("Point 2: {X: ${p2.x}, Y: ${p2.y}}")
        println("Distance: ${distance(p1, p2)}")
    }
}


