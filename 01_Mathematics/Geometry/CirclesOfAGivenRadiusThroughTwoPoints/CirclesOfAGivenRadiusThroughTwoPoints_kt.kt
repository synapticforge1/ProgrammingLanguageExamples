import kotlin.math.sqrt

data class Pt(val x: Double, val y: Double)
data class Circle(val x: Double, val y: Double, val r: Double)

fun circlesFromP1P2R(p1: Pt, p2: Pt, r: Double): Pair<Circle, Circle> {
    if (r == 0.0) {
        throw IllegalArgumentException("radius of zero")
    }
    val (x1, y1) = p1
    val (x2, y2) = p2
    if (p1 == p2) {
        throw IllegalArgumentException("coincident points gives infinite number of Circles")
    }

    val dx = x2 - x1
    val dy = y2 - y1

    val q = sqrt(dx * dx + dy * dy)
    if (q > 2.0 * r) {
        throw IllegalArgumentException("separation of points > diameter")
    }

    val x3 = (x1 + x2) / 2
    val y3 = (y1 + y2) / 2

    val d = sqrt(r * r - (q / 2) * (q / 2))

    val c1 = Circle(x = x3 - d * dy / q,
                    y = y3 + d * dx / q,
                    r = kotlin.math.abs(r))

    val c2 = Circle(x = x3 + d * dy / q,
                    y = y3 - d * dx / q,
                    r = kotlin.math.abs(r))
    return Pair(c1, c2)
}

fun main() {
    val testCases = listOf(
        Pair(Pt(0.1234, 0.9876), Pt(0.8765, 0.2345)) to 2.0,
        Pair(Pt(0.0000, 2.0000), Pt(0.0000, 0.0000)) to 1.0,
        Pair(Pt(0.1234, 0.9876), Pt(0.1234, 0.9876)) to 2.0,
        Pair(Pt(0.1234, 0.9876), Pt(0.8765, 0.2345)) to 0.5,
        Pair(Pt(0.1234, 0.9876), Pt(0.1234, 0.9876)) to 0.0
    )

    for ((points, radius) in testCases) {
        val (p1, p2) = points
        println("Through points:\n  $p1,\n  $p2\n  and radius $radius\nYou can construct the following circles:")
        try {
            val (c1, c2) = circlesFromP1P2R(p1, p2, radius)
            println("  $c1\n  $c2\n")
        } catch (e: IllegalArgumentException) {
            println("  ERROR: ${e.message}\n")
        }
    }
}