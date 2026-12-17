// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (double coordinates, printing; the finalizers are left out because the JVM never runs them at a fixed time). See ATTRIBUTION.md.
import java.util.Locale

open class Point(var x: Double, var y: Double) {
    constructor(): this(0.0, 0.0)

    constructor(x: Double) : this(x, 0.0)

    constructor(p: Point) : this(p.x, p.y)

    override fun toString() = String.format(Locale.ROOT, "<Point x: %f y: %f>", x, y)

    open fun print() = println(this)
}

class Circle(x: Double, y: Double, var r: Double) : Point(x, y) {
    constructor(): this(0.0, 0.0, 1.0)

    constructor(x: Double) : this(x, 0.0, 1.0)

    constructor(x: Double, y: Double) : this(x, y, 1.0)

    constructor(c: Circle) : this(c.x, c.y, c.r)

    constructor(p: Point, r: Double) : this(p.x, p.y, r)

    override fun toString() = String.format(Locale.ROOT, "<Circle x: %f y: %f radius: %f>", x, y, r)

    override fun print() = println(this)
}

fun main(args: Array<String>) {
    val list = listOf(
        Point(), Point(3.0, 4.0), Point(0.0, 4.0), Point(3.0),
        Circle(), Circle(3.0, 4.0), Circle(3.0, 4.0, 7.0), Circle(0.0, 0.0, 10.0), Circle(127.0)
    )
    for (q in list) q.print()
    val p = Point(1.25, 3.87)
    p.print()
    p.x = 10.81
    p.print()
    val c = Circle(p, 21.4)
    c.print()
    c.x = 1.0
    c.print()
}
