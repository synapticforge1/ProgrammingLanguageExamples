// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and output: the Swing window is gone; it prints the vertices (each value rounded to 14 significant digits, D74) and writes plot.svg (D16). See ATTRIBUTION.md.
import java.io.File
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode

// 14 significant digits, an exact tie going to the even digit (D74); Double.toString is the shortest form
fun fmt(x: Double) = BigDecimal(x).round(MathContext(14, RoundingMode.HALF_EVEN)).toDouble().toString()

// hundredths as an integer, so every language writes the same text: 116.67
fun svgPath(points: List<DoubleArray>): String {
    val sb = StringBuilder()
    for ((i, p) in points.withIndex()) {
        val x = Math.floor(p[0] * 100 + 0.5).toLong()
        val y = Math.floor(p[1] * 100 + 0.5).toLong()
        sb.append(if (i == 0) "M " else "L ").append("${x / 100}.${(x % 100).toString().padStart(2, '0')} ${y / 100}.${(y % 100).toString().padStart(2, '0')} ")
    }
    return sb.append("Z").toString()
}

class SutherlandHodgman {
    val subject = listOf(
        doubleArrayOf( 50.0, 150.0), doubleArrayOf(200.0,  50.0), doubleArrayOf(350.0, 150.0), 
        doubleArrayOf(350.0, 300.0), doubleArrayOf(250.0, 300.0), doubleArrayOf(200.0, 250.0), 
        doubleArrayOf(150.0, 350.0), doubleArrayOf(100.0, 250.0), doubleArrayOf(100.0, 200.0)
    )

    val clipper = listOf(
        doubleArrayOf(100.0, 100.0), doubleArrayOf(300.0, 100.0), 
        doubleArrayOf(300.0, 300.0), doubleArrayOf(100.0, 300.0)
    )

    var result = subject.toMutableList()

    init {
        clipPolygon()
    } 

    private fun clipPolygon() {
        val len = clipper.size
        for (i in 0 until len) { 
            val len2 = result.size
            val input = result
            result = mutableListOf<DoubleArray>() 
            val a = clipper[(i + len - 1) % len]
            val b = clipper[i]
 
            for (j in 0 until len2) {
                val p = input[(j + len2 - 1) % len2]
                val q = input[j]
 
                if (isInside(a, b, q)) {
                    if (!isInside(a, b, p)) result.add(intersection(a, b, p, q))
                    result.add(q)
                } 
                else if (isInside(a, b, p)) result.add(intersection(a, b, p, q))
            }
        }
    } 

    private fun isInside(a: DoubleArray, b: DoubleArray, c: DoubleArray) =
        (a[0] - c[0]) * (b[1] - c[1]) > (a[1] - c[1]) * (b[0] - c[0])

    private fun intersection(a: DoubleArray, b: DoubleArray, 
                             p: DoubleArray, q: DoubleArray): DoubleArray {
        val a1 = b[1] - a[1]
        val b1 = a[0] - b[0]
        val c1 = a1 * a[0] + b1 * a[1]
 
        val a2 = q[1] - p[1]
        val b2 = p[0] - q[0]
        val c2 = a2 * p[0] + b2 * p[1]
 
        val d = a1 * b2 - a2 * b1
        val x = (b2 * c1 - b1 * c2) / d
        val y = (a1 * c2 - a2 * c1) / d
 
        return doubleArrayOf(x, y)
    }
}

fun main() {
    val sh = SutherlandHodgman()
    println("Clipped polygon:")
    for (p in sh.result) println("(${fmt(p[0])}, ${fmt(p[1])})")
    val svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n" +
        "<rect width=\"400\" height=\"400\" fill=\"white\"/>\n" +
        "<path d=\"${svgPath(sh.subject)}\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n" +
        "<path d=\"${svgPath(sh.clipper)}\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n" +
        "<path d=\"${svgPath(sh.result)}\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n" +
        "</svg>\n"
    File("plot.svg").writeBytes(svg.toByteArray(Charsets.UTF_8))
    println("Wrote plot.svg")
}
