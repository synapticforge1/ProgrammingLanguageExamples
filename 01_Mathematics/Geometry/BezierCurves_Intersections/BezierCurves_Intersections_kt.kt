import kotlin.math.abs

class Point(val x: Double, val y: Double)

fun length(ax: Double, ay: Double): Double {
    require(ax is Double)
    require(ay is Double)
    return maxOf(abs(ax), abs(ay))
}

fun compareLengths(ax: Double, ay: Double, bx: Double, by: Double): Int {
    require(ax is Double)
    require(ay is Double)
    require(bx is Double)
    require(by is Double)
    val lenA = length(ax, ay)
    val lenB = length(bx, by)
    return when {
        lenA < lenB -> -1
        lenA > lenB -> 1
        else -> 0
    }
}

fun rectanglesOverlap(a0: Point, a1: Point, b0: Point, b1: Point): Boolean {
    require(a0 is Point)
    require(a1 is Point)
    require(b0 is Point)
    require(b1 is Point)
    return (minOf(a0.x, a1.x) <= maxOf(b0.x, b1.x)
            && minOf(b0.x, b1.x) <= maxOf(a0.x, a1.x)
            && minOf(a0.y, a1.y) <= maxOf(b0.y, b1.y)
            && minOf(b0.y, b1.y) <= maxOf(a0.y, a1.y))
}

fun segmentParameters(a0: Point, a1: Point, b0: Point, b1: Point): Pair<Double, Double>? {
    require(a0 is Point)
    require(a1 is Point)
    require(b0 is Point)
    require(b1 is Point)
    var retval: Pair<Double, Double>? = null
    val axdiff = a1.x - a0.x
    val aydiff = a1.y - a0.y
    val bxdiff = b1.x - b0.x
    val bydiff = b1.y - b0.y
    val denom = (axdiff * bydiff) - (aydiff * bxdiff)
    val anumer = ((bxdiff * a0.y) - (bydiff * a0.x)
            + (b0.x * b1.y) - (b1.x * b0.y))
    val ta = anumer / denom
    if (0.0 <= ta && ta <= 1.0) {
        val bnumer = -((axdiff * b0.y) - (aydiff * b0.x)
                + (a0.x * a1.y) - (a1.x * a0.y))
        val tb = bnumer / denom
        if (0.0 <= tb && tb <= 1.0) {
            retval = Pair(ta, tb)
        }
    }
    return retval
}

class SPower(val c0: Double, val c1: Double, val c2: Double) {
    fun val(t: Double): Double {
        require(t is Double)
        return (c0 + (c1 * t)) * (1.0 - t) + (c2 * t)
    }

    fun centerCoef(t0: Double, t1: Double): Double {
        require(t0 is Double)
        require(t1 is Double)
        return c1 * ((t1 - t0 - t0) * t1 + (t0 * t0))
    }

    fun criticalPoints(): Set<Double> {
        val critpoints = mutableSetOf<Double>()
        if (c1 != 0.0) {
            if (c0 == c2) {
                critpoints.add(0.5)
            } else {
                val t = (0.5 * (c2 + c1 - c0)) / c1
                if (0.0 < t && t < 1.0) {
                    critpoints.add(t)
                }
            }
        }
        return critpoints
    }
}

class Curve(val x: SPower, val y: SPower) {
    companion object {
        fun fromControls(ctl0: Point, ctl1: Point, ctl2: Point): Curve {
            require(ctl0 is Point)
            require(ctl1 is Point)
            require(ctl2 is Point)
            val c0x = ctl0.x
            val c0y = ctl0.y
            val c1x = (2.0 * ctl1.x) - ctl0.x - ctl2.x
            val c1y = (2.0 * ctl1.y) - ctl0.y - ctl2.y
            val c2x = ctl2.x
            val c2y = ctl2.y
            return Curve(SPower(c0x, c1x, c2x), SPower(c0y, c1y, c2y))
        }
    }

    fun val(t: Double): Point {
        require(t is Double)
        return Point(x.val(t), y.val(t))
    }

    fun criticalPoints(): Set<Double> {
        return (x.criticalPoints() or y.criticalPoints())
    }
}

class Portion(val curve: Curve, val t0: Double, val t1: Double, val endpt0: Point, val endpt1: Point) {
    companion object {
        const val defaultNumPieces = 2
    }

    fun flatEnough(tol: Double): Boolean {
        val xcentercoef = curve.x.centerCoef(t0, t1)
        val ycentercoef = curve.y.centerCoef(t0, t1)
        val xlen = endpt1.x - endpt0.x
        val ylen = endpt1.y - endpt0.y
        return compareLengths(0.25 * xcentercoef, 0.25 * ycentercoef, tol * xlen, tol * ylen) <= 0
    }

    fun split(numPieces: Int = defaultNumPieces): List<Portion> {
        require(numPieces is Int)
        require(numPieces >= 2)
        val k = 1.0 / numPieces
        val ts = (1 until numPieces).map { (1.0 - (k * it)) * t0 + (k * it) * t1 }
        val vals = ts.map { curve.val(it) }
        val newTs = listOf(t0) + ts + listOf(t1)
        val newVals = listOf(endpt0) + vals + listOf(endpt1)
        return (0 until newTs.size - 1).map { Portion(curve, newTs[it], newTs[it + 1], newVals[it], newVals[it + 1]) }
    }
}

fun findIntersections(p: Curve, q: Curve, tol: Double): List<Pair<Double, Double>> {
    require(p is Curve)
    require(q is Curve)
    val tp = listOf(0.0) + p.criticalPoints().sorted() + listOf(1.0)
    val tq = listOf(0.0) + q.criticalPoints().sorted() + listOf(1.0)
    val workload = mutableSetOf<Pair<Portion, Portion>>()
    for (i in 0 until tp.size - 1) {
        for (j in 0 until tq.size - 1) {
            workload.add(Pair(Portion(p, tp[i], tp[i + 1], p.val(tp[i]), p.val(tp[i + 1])),
                    Portion(q, tq[j], tq[j + 1], q.val(tq[j]), q.val(tq[j + 1]))))
        }
    }
    val intersections = mutableListOf<Pair<Double, Double>>()
    while (workload.isNotEmpty()) {
        val (pportion, qportion) = workload.first()
        workload.remove(pportion to qportion)
        if (rectanglesOverlap(pportion.endpt0, pportion.endpt1, qportion.endpt0, qportion.endpt1)) {
            if (pportion.flatEnough(tol)) {
                if (qportion.flatEnough(tol)) {
                    val params = segmentParameters(pportion.endpt0, pportion.endpt1, qportion.endpt0, qportion.endpt1)
                    if (params != null) {
                        val (tp, tq) = params
                        val newTp = (1 - tp) * pportion.t0 + tp * pportion.t1
                        val newTq = (1 - tq) * qportion.t0 + tq * qportion.t1
                        intersections.add(Pair(newTp, newTq))
                    }
                } else {
                    workload.addAll(qportion.split())
                }
            } else {
                if (qportion.flatEnough(tol)) {
                    workload.addAll(pportion.split())
                } else {
                    workload.addAll(pportion.split().flatMap { pport -> qportion.split().map { qport -> pport to qport } })
                }
            }
        }
    }
    return intersections
}

fun main() {
    val flatnessTolerance = 0.0001
    val minimumSpacing = 0.000001
    val p = Curve.fromControls(Point(-1.0, 0.0), Point(0.0, 10.0), Point(1.0, 0.0))
    val q = Curve.fromControls(Point(2.0, 1.0), Point(-8.0, 2.0), Point(2.0, 3.0))
    val intersections = mutableMapOf<Double, Pair<Double, Double>>()
    for ((tp, tq) in findIntersections(p, q, flatnessTolerance)) {
        val pval = p.val(tp)
        val qval = q.val(tq)
        if (intersections.all { (t, (p, q)) ->
                    (minimumSpacing <= length(pval.x - p, pval.y - q))
                            && (minimumSpacing <= length(qval.x - p, qval.y - q))
                }) {
            intersections[tp] = Pair(pval.x, pval.y) to Pair(qval.x, qval.y)
        }
    }
    println()
    println("          convex up                " +
            "                   convex left")
    intersections.toSortedMap().forEach { (t, (p, q)) ->
        println("%11.8f   (%11.8f, %11.8f)     %11.8f   (%11.8f, %11.8f)".format(t, p.first, p.second, t, q.first, q.second))
    }
    println()
}


