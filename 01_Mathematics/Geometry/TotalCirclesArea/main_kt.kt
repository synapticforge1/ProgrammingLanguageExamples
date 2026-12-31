// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (the Rosetta Code Kotlin solution uses a different method and prints a different result, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are rounded to 14 significant digits (fmt).
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode
import java.util.Locale

class Circle(val x: Double, val y: Double, val r: Double)

// 14 significant digits, an exact tie going to the even digit; Double.toString is the shortest form
fun fmt(x: Double) = BigDecimal(x).round(MathContext(14, RoundingMode.HALF_EVEN)).toDouble().toString()

// Van der Corput sequence, term n in the given base
fun vdc(n0: Long, base: Int): Double {
    var n = n0
    var v = 0.0
    var denom = 1.0
    while (n > 0) {
        denom *= base
        val rem = n % base
        n /= base
        v += rem / denom
    }
    return v
}

fun boundingBox(cs: List<Circle>): DoubleArray {
    var minx = Double.POSITIVE_INFINITY
    var maxx = Double.NEGATIVE_INFINITY
    var miny = Double.POSITIVE_INFINITY
    var maxy = Double.NEGATIVE_INFINITY
    for (c in cs) {
        minx = minOf(minx, c.x - c.r)
        maxx = maxOf(maxx, c.x + c.r)
        miny = minOf(miny, c.y - c.r)
        maxy = maxOf(maxy, c.y + c.r)
    }
    return doubleArrayOf(minx, maxx, miny, maxy)
}

fun circleIsInCircle(c1: Circle, c2: Circle): Boolean {
    val dx = c2.x - c1.x
    val dy = c2.y - c1.y
    return dx * dx + dy * dy <= (c1.r - c2.r) * (c1.r - c2.r)
}

fun removeCoveredCircles(cs: MutableList<Circle>) {
    var i = 0
    while (i < cs.size) {
        var j = cs.size - 1
        while (j > i) {
            if (circleIsInCircle(cs[i], cs[j])) cs.removeAt(j)
            j--
        }
        i++
    }
}

fun main() {
    val circles = mutableListOf(
        Circle(1.6417233788, 1.6121789534, 0.0848270516),
        Circle(-1.4944608174, 1.2077959613, 1.1039549836),
        Circle(0.6110294452, -0.6907087527, 0.9089162485),
        Circle(0.3844862411, 0.2923344616, 0.2375743054),
        Circle(-0.2495892950, -0.3832854473, 1.0845181219),
        Circle(1.7813504266, 1.6178237031, 0.8162655711),
        Circle(-0.1985249206, -0.8343333301, 0.0538864941),
        Circle(-1.7011985145, -0.1263820964, 0.4776976918),
        Circle(-0.4319462812, 1.4104420482, 0.7886291537),
        Circle(0.2178372997, -0.9499557344, 0.0357871187),
        Circle(-0.6294854565, -1.3078893852, 0.7653357688),
        Circle(1.7952608455, 0.6281269104, 0.2727652452),
        Circle(1.4168575317, 1.0683357171, 1.1016025378),
        Circle(1.4637371396, 0.9463877418, 1.1846214562),
        Circle(-0.5263668798, 1.7315156631, 1.4428514068),
        Circle(-1.2197352481, 0.9144146579, 1.0727263474),
        Circle(-0.1389358881, 0.1092805780, 0.7350208828),
        Circle(1.5293954595, 0.0030278255, 1.2472867347),
        Circle(-0.5258728625, 1.3782633069, 1.3495508831),
        Circle(-0.1403562064, 0.2437382535, 1.3804956588),
        Circle(0.8055826339, -0.0482092025, 0.3327165165),
        Circle(-0.6311979224, 0.7184578971, 0.2491045282),
        Circle(1.4685857879, -0.8347049536, 1.3670667538),
        Circle(-0.6855727502, 1.6465021616, 1.0593087096),
        Circle(0.0152957411, 0.0638919221, 0.9771215985)
    )
    circles.sortByDescending { it.r }

    println("Originally ${circles.size} circles")
    var bb = boundingBox(circles)
    println("Bounding box: (${fmt(bb[0])}, ${fmt(bb[1])}, ${fmt(bb[2])}, ${fmt(bb[3])})")
    removeCoveredCircles(circles)
    println("  down to ${circles.size}  due to some being wholly covered by others")

    bb = boundingBox(circles)
    val minx = bb[0]
    val maxx = bb[1]
    val miny = bb[2]
    val maxy = bb[3]
    val circles2 = circles.map { Circle(it.x - minx, it.y - miny, it.r * it.r) }
    val scalex = maxx - minx
    val scaley = maxy - miny
    var pcount = 0L
    var inside = 0L
    var last = ""

    while (true) {
        pcount++
        val px = vdc(pcount - 1, 2) * scalex
        val py = vdc(pcount - 1, 3) * scaley
        for (c in circles2) {
            val dx = px - c.x
            val dy = py - c.y
            if (dx * dx + dy * dy <= c.r) {
                inside++
                break
            }
        }
        if (pcount % 100000 == 0L) {
            val area = (inside.toDouble() / pcount.toDouble()) * scalex * scaley
            println("Points: ${pcount.toString().padStart(8)}, Area estimate: ${fmt(area)}")
            val cur = String.format(Locale.ROOT, "%.4f", area)
            if (cur == last) break
            last = cur
        }
    }

    println("The value has settled to $last")
}
