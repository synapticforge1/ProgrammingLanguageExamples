// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Transliterated from main_java.java (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.util.Locale

fun aitken(p0: Double): Double {
    val p1 = f(p0)
    val p2 = f(p1)
    val p1m0 = p1 - p0
    return p0 - p1m0 * p1m0 / (p2 - 2.0 * p1 + p0)
}

fun steffensenAitken(pinit: Double, tol: Double, maxiter: Int): Double? {
    var p0 = pinit
    var p = aitken(p0)
    var iter = 1
    while (Math.abs(p - p0) > tol && iter < maxiter) {
        p0 = p
        p = aitken(p0)
        iter++
    }
    return if (Math.abs(p - p0) > tol) null else p
}

fun deCasteljau(c0: Double, c1: Double, c2: Double, t: Double): Double {
    val s = 1.0 - t
    val c01 = s * c0 + t * c1
    val c12 = s * c1 + t * c2
    return s * c01 + t * c12
}

fun xConvexLeftParabola(t: Double) = deCasteljau(2.0, -8.0, 2.0, t)

fun yConvexRightParabola(t: Double) = deCasteljau(1.0, 2.0, 3.0, t)

fun implicitEquation(x: Double, y: Double) = 5.0 * x * x + y - 5.0

fun f(t: Double) = implicitEquation(xConvexLeftParabola(t), yConvexRightParabola(t)) + t

fun main() {
    var t0 = 0.0
    for (i in 0 until 11) {
        print("t0 = %.1f : ".format(Locale.ROOT, t0))
        val t = steffensenAitken(t0, 0.00000001, 1000)
        if (t == null) {
            println("no answer")
        } else {
            val x = xConvexLeftParabola(t)
            val y = yConvexRightParabola(t)
            if (Math.abs(implicitEquation(x, y)) <= 0.000001) {
                println("intersection at (%.10f, %.10f)".format(Locale.ROOT, x, y))
            } else {
                println("spurious solution")
            }
        }
        t0 += 0.1
    }
}
