// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and output format (the output of main_py.py, each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode

// 14 significant digits, an exact tie going to the even digit (D74); Double.toString is the shortest form
fun fmt(x: Double) = BigDecimal(x).round(MathContext(14, RoundingMode.HALF_EVEN)).toDouble().toString()

class Vector2D(val x: Double, val y: Double) {
    operator fun plus(v: Vector2D) = Vector2D(x + v.x, y + v.y)

    operator fun minus(v: Vector2D) = Vector2D(x - v.x, y - v.y)

    operator fun times(s: Double) = Vector2D(s * x, s * y)

    operator fun div(s: Double) = Vector2D(x / s, y / s)

    override fun toString() = "Vector(slope=${fmt(y / x)}, length=${fmt(Math.sqrt(x * x + y * y))})"

    companion object {
        // the vector of the given slope and length, as main_py.py builds it
        fun fromSlope(slope: Double, length: Double): Vector2D {
            val angle = Math.atan(slope)
            return Vector2D(length * Math.sin(angle), length * Math.cos(angle))
        }
    }
}

fun main(args: Array<String>) {
    val v1 = Vector2D.fromSlope(1.0, 1.0)
    println("Pretty print:")
    println(v1)
    println()
    println("Addition:")
    val v2 = v1 + v1
    println(v2)
    println()
    println("Subtraction:")
    println(v2 - v1)
    println()
    println("Multiplication:")
    println(v1 * 2.0)
    println()
    println("Division:")
    println(v2 / 2.0)
}
