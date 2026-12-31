// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and output format (the lines of main_py.py; the error messages and the order of the checks follow main_py, the diameter case gives two equal circles; each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode
import java.util.Locale

typealias IAE = IllegalArgumentException

// 14 significant digits, an exact tie going to the even digit (D74); Double.toString is the shortest form
fun fmt(x: Double) = BigDecimal(x).round(MathContext(14, RoundingMode.HALF_EVEN)).toDouble().toString()

class Point(val x: Double, val y: Double) {
    fun distanceFrom(other: Point): Double {
        val dx = x - other.x
        val dy = y - other.y
        return Math.sqrt(dx * dx + dy * dy )
    }

    override fun equals(other: Any?): Boolean {
        if (other == null || other !is Point) return false
        return (x == other.x && y == other.y)
    }

    override fun toString() = "Pt(x=${fmt(x)}, y=${fmt(y)})"
}

fun circle(c: Point, r: Double) = "Circle(x=${fmt(c.x)}, y=${fmt(c.y)}, r=${fmt(Math.abs(r))})"

fun findCircles(p1: Point, p2: Point, r: Double): Pair<Point, Point> {
    if (r == 0.0) throw IAE("radius of zero")
    if (p1 == p2) throw IAE("coincident points gives infinite number of Circles")
    val distance = p1.distanceFrom(p2)
    val diameter = 2.0 * r
    if (distance > diameter) throw IAE("separation of points > diameter")
    val center = Point((p1.x + p2.x) / 2.0, (p1.y + p2.y) / 2.0)
    if (distance == diameter) return center to center
    val mirrorDistance = Math.sqrt(r * r - distance * distance / 4.0)
    val dx =  (p2.x - p1.x) * mirrorDistance / distance
    val dy =  (p2.y - p1.y) * mirrorDistance / distance
    return Point(center.x - dy, center.y + dx) to
           Point(center.x + dy, center.y - dx)
}

fun main(args: Array<String>) {
    System.setOut(java.io.PrintStream(System.out, true, "UTF-8"))
    val p = arrayOf(
        Point(0.1234, 0.9876),
        Point(0.8765, 0.2345),
        Point(0.0000, 2.0000),
        Point(0.0000, 0.0000)
    )
    val points = arrayOf(
        p[0] to p[1], p[2] to p[3], p[0] to p[0], p[0] to p[1], p[0] to p[0]
    )
    val radii = doubleArrayOf(2.0, 1.0, 2.0, 0.5, 0.0)
    for (i in 0..4) {
        val (p1, p2) = points[i]
        val r  = radii[i]
        print(String.format(Locale.ROOT, "Through points:\n  %s,\n  %s\n  and radius %f\nYou can construct the following circles:\n", p1, p2, r))
        try {
            val (c1, c2) = findCircles(p1, p2, r)
            print("  ${circle(c1, r)}\n  ${circle(c2, r)}\n\n")
        }
        catch(ex: IllegalArgumentException) {
            print("  ERROR: ${ex.message}\n\n")
        }
    }
}
