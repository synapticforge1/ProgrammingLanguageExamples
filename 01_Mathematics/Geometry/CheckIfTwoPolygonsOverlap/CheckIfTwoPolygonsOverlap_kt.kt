data class Vector2(val x: Double, val y: Double)
data class Projection(val min: Double, val max: Double)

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

fun polygonsOverlap(poly1: Array<DoubleArray>, poly2: Array<DoubleArray>): Boolean {
    val axes1 = Array(poly1.size) { Vector2(0.0, 0.0) }
    val axes2 = Array(poly2.size) { Vector2(0.0, 0.0) }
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

fun printPoly(poly: Array<DoubleArray>) {
    print("{ ")
    for ((i, vertex) in poly.withIndex()) {
        print("{${vertex[0]}, ${vertex[1]}}")
        if (i < poly.size - 1) print(", ")
    }
    println(" }")
}

fun main() {
    val poly1 = arrayOf(doubleArrayOf(0.0, 0.0), doubleArrayOf(0.0, 2.0), doubleArrayOf(1.0, 4.0), doubleArrayOf(2.0, 2.0), doubleArrayOf(2.0, 0.0))
    val poly2 = arrayOf(doubleArrayOf(4.0, 0.0), doubleArrayOf(4.0, 2.0), doubleArrayOf(5.0, 4.0), doubleArrayOf(6.0, 2.0), doubleArrayOf(6.0, 0.0))
    val poly3 = arrayOf(doubleArrayOf(1.0, 0.0), doubleArrayOf(1.0, 2.0), doubleArrayOf(5.0, 4.0), doubleArrayOf(9.0, 2.0), doubleArrayOf(9.0, 0.0))

    println("poly1 = ")
    printPoly(poly1)
    println("poly2 = ")
    printPoly(poly2)
    println("poly3 = ")
    printPoly(poly3)
    println()

    println("poly1 and poly2 overlap? ${polygonsOverlap(poly1, poly2)}")
    println("poly1 and poly3 overlap? ${polygonsOverlap(poly1, poly3)}")
    println("poly2 and poly3 overlap? ${polygonsOverlap(poly2, poly3)}")
}