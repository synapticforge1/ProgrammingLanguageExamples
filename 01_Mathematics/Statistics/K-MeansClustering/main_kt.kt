// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a Double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each, instead of printing PostScript. Stops when no point changes its cluster.

import java.io.File
import java.util.Locale
import kotlin.math.*

data class Point(var x: Double, var y: Double, var group: Int)

typealias LPoint = List<Point>
typealias MLPoint = MutableList<Point>

val origin get() = Point(0.0, 0.0, 0)
val hugeVal = Double.POSITIVE_INFINITY

const val RAND_MAX = 2147483647L
const val PTS = 30_000
const val K = 6
const val XBOX = 300
const val YBOX = 200
const val STDV = 30
const val W = XBOX + 2 * STDV
const val H = YBOX + 2 * STDV

var state = 1L

fun rand(): Long {
    state = state * 48271 % RAND_MAX
    return state
}

fun randf(m: Double) = rand() / RAND_MAX.toDouble() * m

fun gauss(mean: Double, stdv: Int): Double {
    var total = 0L
    repeat(12) { total += rand() }
    return mean + stdv * (total / RAND_MAX.toDouble() - 6)
}

fun toGrid(v: Double) = floor(v * 16 + 0.5) / 16

/* the origin of each cluster and the points, normally distributed around the origins */
fun genXY(count: Int, nCluster: Int): Pair<LPoint, LPoint> {
    val origins = List(nCluster) { origin }
    val pts = List(count) { origin }
    var n = 0
    for (i in 0 until nCluster) {
        origins[i].x = randf(XBOX.toDouble())
        origins[i].y = randf(YBOX.toDouble())
        for (j in 0 until count / nCluster) {
            pts[n].x = toGrid(gauss(origins[i].x, STDV))
            pts[n].y = toGrid(gauss(origins[i].y, STDV))
            pts[n].group = i
            n++
        }
    }
    return origins to pts
}

fun dist2(a: Point, b: Point): Double {
    val x = a.x - b.x
    val y = a.y - b.y
    return x * x + y * y
}

fun nearest(pt: Point, cent: LPoint, nCluster: Int): Pair<Int, Double> {
    var minD = hugeVal
    var minI = pt.group
    for (i in 0 until nCluster) {
        val d = dist2(cent[i], pt)
        if (minD > d) {
            minD = d
            minI = i
        }
    }
    return minI to minD
}

fun kpp(pts: LPoint, len: Int, cent: MLPoint) {
    val nCent = cent.size
    val d = DoubleArray(len)
    cent[0] = pts[(rand() % len).toInt()].copy()
    for (nCluster in 1 until nCent) {
        var sum = 0.0
        for (j in 0 until len) {
            d[j] = nearest(pts[j], cent, nCluster).second
            sum += d[j]
        }
        sum = randf(sum)
        for (j in 0 until len) {
            sum -= d[j]
            if (sum > 0.0) continue
            cent[nCluster] = pts[j].copy()
            break
        }
    }
    for (j in 0 until len) pts[j].group = nearest(pts[j], cent, nCent).first
}

fun lloyd(pts: LPoint, len: Int, nCluster: Int): LPoint {
    val cent = MutableList(nCluster) { origin }
    kpp(pts, len, cent)
    do {
        /* group element for centroids are used as counters */
        for (i in 0 until nCluster) {
            with (cent[i]) { x = 0.0; y = 0.0; group = 0 }
        }
        for (j in 0 until len) {
            val p = pts[j]
            val c = cent[p.group]
            with (c) { group++; x += p.x; y += p.y }
        }
        for (i in 0 until nCluster) {
            val c = cent[i]
            if (c.group == 0) continue  /* an empty cluster has no centroid */
            c.x /= c.group
            c.y /= c.group
        }
        var changed = 0

        /* find closest centroid of each point */
        for (j in 0 until len) {
            val p = pts[j]
            val minI = nearest(p, cent, nCluster).first
            if (minI != p.group) {
                changed++
                p.group = minI
            }
        }
    }
    while (changed > 0)

    return cent  /* each centroid's group is its number of points */
}

fun writePpm(pts: LPoint, len: Int, nCluster: Int, name: String) {
    val colors = List(nCluster) { List(3) { (rand() % 10).toInt() } }
    val image = Array(W * H) { listOf(9, 9, 9) }
    for (j in 0 until len) {
        val p = pts[j]
        val x = floor(p.x).toInt() + STDV
        val y = floor(YBOX - p.y).toInt() + STDV
        if (x in 0 until W && y in 0 until H) image[y * W + x] = colors[p.group]
    }
    val sb = StringBuilder("P3\n$W $H\n9\n")
    for (y in 0 until H) {
        sb.append((0 until W).joinToString(" ") { x -> image[y * W + x].joinToString(" ") }).append('\n')
    }
    File(name).writeText(sb.toString())
    val checksum = image.fold(0) { sum, rgb -> rgb.fold(sum) { s, v -> (s * 31 + v) % 1000003 } }
    print("Wrote $name: ${W}x$H, checksum $checksum\n")
}

fun main() {
    val (origins, v) = genXY(PTS, K)
    writePpm(v, PTS, K, "origin.ppm")
    print("\nData set origins:\n    x      y\n")
    for (o in origins) print("%5.1f  %5.1f\n".format(Locale.ROOT, o.x, o.y))

    val c = lloyd(v, PTS, K)
    print("\nCluster centroids, mean distance from centroid, number of points:\n")
    print("    x      y  distance  points\n")
    val dist = DoubleArray(K)
    for (p in v) dist[p.group] += sqrt(dist2(p, c[p.group]))
    for (i in 0 until K) {
        val mean = if (c[i].group == 0) 0.0 else dist[i] / c[i].group
        print("%5.1f  %5.1f  %8.1f  %6d\n".format(Locale.ROOT, c[i].x, c[i].y, mean, c[i].group))
    }
    print("\n")
    writePpm(v, PTS, K, "clusters.ppm")
}
