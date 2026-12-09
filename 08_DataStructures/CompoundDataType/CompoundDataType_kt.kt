// Defines a generic class where x and y can be of any type T
class Point<T>(val x: T, val y: T)

fun main() {
    val p = Point(1.0, 2.5) // p is of type Point<Double>
    println("x=${p.x}, y=${p.y}")
}