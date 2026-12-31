// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun Double.isLong(tolerance: Double = 0.0) =
    (this - Math.floor(this)) <= tolerance || (Math.ceil(this) - this) <= tolerance

class Complex(val real: Double, val imag: Double) {
    fun isLong() = real.isLong() && imag == 0.0
}

fun py(b: Boolean) = if (b) "True" else "False"

fun main() {
    val list = arrayOf(
        Complex(1.0, 0.0), Complex(2.0, 0.0), Complex(3.0, 0.0),
        Complex(4.1, 0.0), Complex(3.0, 4.0), Complex(5.6, 0.0)
    )
    println("[" + list.joinToString(", ") { py(it.isLong()) } + "]")

    println(py(25.000000.isLong()))
    println(py(24.999999.isLong()))
    println(py(25.000100.isLong()))
    println(py((-2.1e120).isLong()))
    println(py((-5e-2).isLong()))
    println(py(Double.NaN.isLong()))
    println(py(Double.POSITIVE_INFINITY.isLong()))
    println(py(Complex(5.0, 0.0).isLong()))
    println(py(Complex(5.0, -5.0).isLong()))
}
