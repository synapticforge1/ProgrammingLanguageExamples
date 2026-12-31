// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
data class Vector2(val x: Double, val y: Double)
data class Projection(val min: Double, val max: Double)
data class Rectangle(val x: Double, val y: Double, val w: Double, val h: Double)

fun dot(v1: Vector2, v2: Vector2): Double {
    return v1.x * v2.x + v1.y * v2.y
}

fun getAxes(poly: Array<DoubleArray>, axes: Array<Vector2>) {
    for (i in poly.indices) {
        val vector1 = Vector2(poly[i][0], poly[i][1])
        val j = if (i + 1 == poly.size) 0 else i + 1
        val vector2 = Vector2(poly[j][0], poly[j][1])
        val edge = Vector2(vector1.x - vector2.x, vector1.y - vector2.y)
        axes[i] = Vector2(-edge.y, edge.x)
    }
}

fun projectOntoAxis(poly: Array<DoubleArray>, axis: Vector2): Projection {
    val vector0 = Vector2(poly[0][0], poly[0][1])
    var min = dot(axis, vector0)
    var max = min
    for (i in 1 until poly.size) {
        val vector = Vector2(poly[i][0], poly[i][1])
        val p = dot(axis, vector)
        if (p < min) {
            min = p
        } else if (p > max) {
            max = p
        }
    }
    return Projection(min, max)
}

fun projectionsOverlap(proj1: Projection, proj2: Projection): Boolean {
    if (proj1.max < proj2.min) return false
    if (proj2.max < proj1.min) return false
    return true
}

fun rectToPolygon(r: Rectangle, poly: Array<DoubleArray>) {
    poly[0] = doubleArrayOf(r.x, r.y)
    poly[1] = doubleArrayOf(r.x, r.y + r.h)
    poly[2] = doubleArrayOf(r.x + r.w, r.y + r.h)
    poly[3] = doubleArrayOf(r.x + r.w, r.y)
}

fun polygonOverlapsRect(poly1: Array<DoubleArray>, rect: Rectangle): Boolean {
    val len2 = 4
    val axes1 = Array(poly1.size) { Vector2(0.0, 0.0) }
    val axes2 = Array(len2) { Vector2(0.0, 0.0) }
    val poly2 = Array(len2) { DoubleArray(2) }
    rectToPolygon(rect, poly2)
    getAxes(poly1, axes1)
    getAxes(poly2, axes2)
    for (axis in axes1) {
        val proj1 = projectOntoAxis(poly1, axis)
        val proj2 = projectOntoAxis(poly2, axis)
        if (!projectionsOverlap(proj1, proj2)) return false
    }
    for (axis in axes2) {
        val proj1 = projectOntoAxis(poly1, axis)
        val proj2 = projectOntoAxis(poly2, axis)
        if (!projectionsOverlap(proj1, proj2)) return false
    }
    return true
}

fun polyString(poly: Array<DoubleArray>): String {
    return "{ " + poly.joinToString(", ") { "{${it[0].toInt()}, ${it[1].toInt()}}" } + " }"
}

fun pyBool(b: Boolean): String = if (b) "True" else "False"

fun main() {
    val poly = arrayOf(doubleArrayOf(0.0, 0.0), doubleArrayOf(0.0, 2.0), doubleArrayOf(1.0, 4.0), doubleArrayOf(2.0, 2.0), doubleArrayOf(2.0, 0.0))
    val poly2 = Array(4) { DoubleArray(2) }
    val rect1 = Rectangle(4.0, 0.0, 2.0, 2.0)
    val rect2 = Rectangle(1.0, 0.0, 8.0, 2.0)
    rectToPolygon(rect1, poly2)
    println("poly = ${polyString(poly)},   rect1 = ${polyString(poly2)}   =>   poly and rect1 overlap? ${pyBool(polygonOverlapsRect(poly, rect1))}")
    rectToPolygon(rect2, poly2)
    println("poly = ${polyString(poly)},   rect2 = ${polyString(poly2)}   =>   poly and rect2 overlap? ${pyBool(polygonOverlapsRect(poly, rect2))}")
}
