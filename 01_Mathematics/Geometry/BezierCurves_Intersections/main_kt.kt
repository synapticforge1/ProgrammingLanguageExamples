// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_c.c (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
import java.io.PrintStream
import java.util.Locale
import kotlin.math.abs

class Spline(val c0: Double, val c1: Double, val c2: Double)
class Curve(val x: Spline, val y: Spline)

fun bernsteinToSpower(b0: Double, b1: Double, b2: Double) = Spline(b0, (2 * b1) - b0 - b2, b2)

fun splinePortion(s: Spline, t0: Double, t1: Double): Spline {
    val t0t0 = t0 * t0
    val t0t1 = t0 * t1
    val t1t1 = t1 * t1
    val c2p1m0 = s.c2 + s.c1 - s.c0
    return Spline(
        s.c0 + (c2p1m0 * t0) - (s.c1 * t0t0),
        (s.c1 * t1t1) - (2 * s.c1 * t0t1) + (s.c1 * t0t0),
        s.c0 + (c2p1m0 * t1) - (s.c1 * t1t1))
}

fun curvePortion(c: Curve, t0: Double, t1: Double) =
    Curve(splinePortion(c.x, t0, t1), splinePortion(c.y, t0, t1))

fun flatEnough(c: Curve, tol: Double): Boolean {
    val dx = c.x.c2 - c.x.c0
    val dy = c.y.c2 - c.y.c0
    val errorSquared = 0.125 * ((c.x.c1 * c.x.c1) + (c.y.c1 * c.y.c1))
    val lengthSquared = (dx * dx) + (dy * dy)
    return errorSquared <= lengthSquared * tol * tol
}

// Returns (x, y), or null when the segments do not intersect.
fun testLineSegmentIntersection(ax0: Double, ax1: Double, ay0: Double, ay1: Double,
                                bx0: Double, bx1: Double, by0: Double, by1: Double): DoubleArray? {
    val anumer = ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0)
    val bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0)
    val denom = ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0))
    val ta = anumer / denom
    val tb = bnumer / denom
    if (0 <= ta && ta <= 1 && 0 <= tb && tb <= 1) {
        return doubleArrayOf(((1 - ta) * ax0) + (ta * ax1), ((1 - ta) * ay0) + (ta * ay1))
    }
    return null
}

fun tooClose(x: Double, y: Double, pts: List<DoubleArray>, spacing: Double): Boolean =
    pts.any { abs(x - it[0]) < spacing && abs(y - it[1]) < spacing }

fun recursion(tp0: Double, tp1: Double, tq0: Double, tq1: Double, P: Curve, Q: Curve,
              tol: Double, spacing: Double, maxPoints: Int, pts: MutableList<DoubleArray>) {
    if (pts.size == maxPoints) {
        return
    } else if (!flatEnough(curvePortion(P, tp0, tp1), tol)) {
        val tpHalf = (0.5 * tp0) + (0.5 * tp1)
        if (!flatEnough(curvePortion(Q, tq0, tq1), tol)) {
            val tqHalf = (0.5 * tq0) + (0.5 * tq1)
            recursion(tp0, tpHalf, tq0, tqHalf, P, Q, tol, spacing, maxPoints, pts)
            recursion(tp0, tpHalf, tqHalf, tq1, P, Q, tol, spacing, maxPoints, pts)
            recursion(tpHalf, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, pts)
            recursion(tpHalf, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, pts)
        } else {
            recursion(tp0, tpHalf, tq0, tq1, P, Q, tol, spacing, maxPoints, pts)
            recursion(tpHalf, tp1, tq0, tq1, P, Q, tol, spacing, maxPoints, pts)
        }
    } else if (!flatEnough(curvePortion(Q, tq0, tq1), tol)) {
        val tqHalf = (0.5 * tq0) + (0.5 * tq1)
        recursion(tp0, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, pts)
        recursion(tp0, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, pts)
    } else {
        val p1 = curvePortion(P, tp0, tp1)
        val q1 = curvePortion(Q, tq0, tq1)
        val xy = testLineSegmentIntersection(p1.x.c0, p1.x.c2, p1.y.c0, p1.y.c2,
                                             q1.x.c0, q1.x.c2, q1.y.c0, q1.y.c2)
        if (xy != null && !tooClose(xy[0], xy[1], pts, spacing)) {
            pts.add(xy)
        }
    }
}

fun main() {
    val out = PrintStream(System.out, false, "UTF-8")
    val P = Curve(bernsteinToSpower(-1.0, 0.0, 1.0), bernsteinToSpower(0.0, 10.0, 0.0))
    val Q = Curve(bernsteinToSpower(2.0, -8.0, 2.0), bernsteinToSpower(1.0, 2.0, 3.0))
    val flatnessTolerance = 0.001
    val pointSpacing = 0.000001 // max norm minimum spacing
    val maxPoints = 10
    val pts = mutableListOf<DoubleArray>()
    recursion(0.0, 1.0, 0.0, 1.0, P, Q, flatnessTolerance, pointSpacing, maxPoints, pts)
    for (p in pts) {
        out.println(String.format(Locale.ROOT, "(%.6f, %.6f)", p[0], p[1]))
    }
    out.flush()
}
