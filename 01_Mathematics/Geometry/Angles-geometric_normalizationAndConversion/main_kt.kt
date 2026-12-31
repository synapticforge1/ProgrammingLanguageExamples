// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py's table: normalization keeps the sign by subtracting a full turn instead of %, each value rounded to 4 decimals). See ATTRIBUTION.md.
import java.io.PrintStream

const val DEGREE = 360.0
const val GRADIAN = 400.0
const val MIL = 6400.0
const val RADIAN = 2 * Math.PI

fun normalize(a: Double, n: Double): Double {
    var x = a
    while (x <= -n) x += n
    while (x >= n) x -= n
    return x
}

fun d2d(a: Double) = normalize(a, DEGREE)
fun d2g(a: Double) = a * (GRADIAN / DEGREE)
fun d2m(a: Double) = a * (MIL / DEGREE)
fun d2r(a: Double) = a * (RADIAN / 360)
fun g2d(a: Double) = a * (DEGREE / GRADIAN)
fun g2g(a: Double) = normalize(a, GRADIAN)
fun g2m(a: Double) = a * (MIL / GRADIAN)
fun g2r(a: Double) = a * (RADIAN / GRADIAN)
fun m2d(a: Double) = a * (DEGREE / MIL)
fun m2g(a: Double) = a * (GRADIAN / MIL)
fun m2m(a: Double) = normalize(a, MIL)
fun m2r(a: Double) = a * (RADIAN / MIL)
fun r2d(a: Double) = a * (DEGREE / RADIAN)
fun r2g(a: Double) = a * (GRADIAN / RADIAN)
fun r2m(a: Double) = a * (MIL / RADIAN)
fun r2r(a: Double) = normalize(a, RADIAN)

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
fun fmt(x: Double): String {
    val a = Math.abs(x)
    val p = a * 10000.0
    val c = 134217729.0 * a
    val ah = c - (c - a)
    val al = a - ah
    val e = (ah * 10000.0 - p) + al * 10000.0
    val r = Math.floor(p)
    val t = (p - r) - 0.5
    var n = r.toLong()
    if (t > 0 || (t == 0.0 && e > 0)) n++
    else if (t == 0.0 && e == 0.0 && n % 2 == 1L) n++
    var frac = (10000 + n % 10000).toString().substring(1).trimEnd('0')
    if (frac.isEmpty()) frac = "0"
    return (if (x < 0) "-" else "") + (n / 10000) + "." + frac
}

fun pad(s: String) = s.padEnd(16)

fun main() {
    val out = PrintStream(System.out, false, "UTF-8")
    val angles = listOf(-2.0, -1.0, 0.0, 1.0, 2.0, 6.2831853, 16.0, 57.2957795, 359.0, 399.0, 6399.0, 1000000.0)
    val names = listOf("Degrees", "Gradians", "Mils", "Radians")
    val normal = listOf(::d2d, ::g2g, ::m2m, ::r2r)
    val same = { a: Double -> a }
    val convert = listOf(
        listOf(same, ::d2g, ::d2m, ::d2r),
        listOf(::g2d, same, ::g2m, ::g2r),
        listOf(::m2d, ::m2g, same, ::m2r),
        listOf(::r2d, ::r2g, ::r2m, same))
    out.println(pad("Angle") + pad("Normalized") + pad("Unit") + pad("Degrees") + pad("Gradians") + pad("Mils") + "Radians")
    for (angle in angles) {
        for (i in 0 until 4) {
            val n = normal[i](angle)
            var line = pad(fmt(angle)) + pad(fmt(n)) + pad(names[i])
            for (j in 0 until 4) {
                val s = fmt(convert[i][j](n))
                line += if (j < 3) pad(s) else s
            }
            out.println(line)
        }
    }
    out.flush()
}
