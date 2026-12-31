// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Output follows main_py.py (the standard, D5): only the printing (polyString, report, main) differs from the Rosetta Code solution.
import kotlin.math.*

data class Vector2(val x: Double, val y: Double) {
    fun dot(other: Vector2): Double = this.x * other.x + this.y * other.y
}

class Projection(var min: Double = Double.POSITIVE_INFINITY, var max: Double = Double.NEGATIVE_INFINITY) {
    fun overlaps(proj2: Projection): Boolean = !(this.max < proj2.min || proj2.max < this.min)
}

class Polygon(vertices: List<Pair<Double, Double>>) {
    private val vertices: List<Vector2> = vertices.map { Vector2(it.first, it.second) }
    private val axes: List<Vector2> = getAxes()

    public fun getVertices(): List<Vector2> { return vertices}


    private fun getAxes(): List<Vector2> {
        val axes = mutableListOf<Vector2>()
        for (i in vertices.indices) {
            val vertex1 = vertices[i]
            val vertex2 = if (i + 1 == vertices.size) vertices[0] else vertices[i + 1]
            val edge = Vector2(vertex1.x - vertex2.x, vertex1.y - vertex2.y)
            axes.add(Vector2(-edge.y, edge.x))
        }
        return axes
    }

    fun projectionOnAxis(axis: Vector2): Projection {
        return Projection().apply {
            vertices.forEach { vertex ->
                val p = axis.dot(vertex)
                if (p < min) min = p
                if (p > max) max = p
            }
        }
    }

    fun overlaps(other: Polygon): Boolean {
        (this.axes + other.axes).forEach { axis ->
            val proj1 = this.projectionOnAxis(axis)
            val proj2 = other.projectionOnAxis(axis)
            if (!proj1.overlaps(proj2)) return false
        }
        return true
    }
}

fun polyString(p: Polygon): String =
    "{" + p.getVertices().joinToString(", ") { "{" + it.x.toLong() + ", " + it.y.toLong() + "}" } + "}"

fun report(n1: String, p1: Polygon, n2: String, p2: Polygon) {
    val r = if (p1.overlaps(p2)) "True" else "False"
    println("$n1 = ${polyString(p1)}, \n$n2 = ${polyString(p2)} \n=> $n1 and $n2 overlap? $r\n")
}

fun main() {
    val poly1 = Polygon(listOf(0.0 to 0.0, 0.0 to 2.0, 1.0 to 4.0, 2.0 to 2.0, 2.0 to 0.0))
    val poly2 = Polygon(listOf(4.0 to 0.0, 4.0 to 2.0, 5.0 to 4.0, 6.0 to 2.0, 6.0 to 0.0))
    val poly3 = Polygon(listOf(1.0 to 0.0, 1.0 to 2.0, 5.0 to 4.0, 9.0 to 2.0, 9.0 to 0.0))

    report("poly1", poly1, "poly2", poly2)
    report("poly1", poly1, "poly3", poly3)
    report("poly2", poly2, "poly3", poly3)
}
