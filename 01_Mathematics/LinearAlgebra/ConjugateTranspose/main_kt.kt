// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and output of main_py.py. See ATTRIBUTION.md.
// Changed from the Rosetta Code code: the printing is main_py.py's "%g%+gj" (Java's %g does not drop trailing zeros, so fmtG does it by hand)
// with the fields right-aligned and its wording ("Hermitian? True."), and the three tests run on the matrix itself.
import java.io.PrintStream

typealias C = Complex
typealias Vector = Array<C>
typealias Matrix = Array<Vector>

// C printf "%g" (6 significant digits) for the values here; plus = always show a sign
fun fmtG(x: Double, plus: Boolean): String {
    val neg = x < 0.0 || (x == 0.0 && 1.0 / x < 0.0)
    val sign = if (neg) "-" else if (plus) "+" else ""
    val a = Math.abs(x)
    if (a == 0.0) return sign + "0"
    val exp = String.format("%.5e", a).substringAfter('e').toInt()
    var body = String.format("%." + Math.max(0, 5 - exp) + "f", a)
    if (body.contains('.')) body = body.trimEnd('0').trimEnd('.')
    return sign + body
}

class Complex(val real: Double, val imag: Double) {

    operator fun plus(other: Complex) =
        Complex(this.real + other.real, this.imag + other.imag)

    operator fun times(other: Complex) =
        Complex(this.real * other.real - this.imag * other.imag,
                this.real * other.imag + this.imag * other.real)

    fun conj() = Complex(this.real, -this.imag)

    /* tolerable equality allowing for rounding of Doubles */
    infix fun teq(other: Complex) =
        Math.abs(this.real - other.real) < 1e-14 &&
        Math.abs(this.imag - other.imag) < 1e-14

    override fun toString() = fmtG(real, false) + fmtG(imag, true) + "j"
}

fun Matrix.conjTranspose(): Matrix {
    val rows = this.size
    val cols = this[0].size
    return Matrix(cols) { i -> Vector(rows) { j -> this[j][i].conj() } }
}

operator fun Matrix.times(other: Matrix): Matrix {
    val rows1 = this.size
    val cols1 = this[0].size
    val rows2 = other.size
    val cols2 = other[0].size
    require(cols1 == rows2)
    val result = Matrix(rows1) { Vector(cols2) { C(0.0, 0.0) } }
    for (i in 0 until rows1) {
        for (j in 0 until cols2) {
            for (k in 0 until rows2) {
                result[i][j] += this[i][k] * other[k][j]
            }
        }
    }
    return result
}

/* tolerable matrix equality using the same concept as for complex numbers */
infix fun Matrix.teq(other: Matrix): Boolean {
    if (this.size != other.size || this[0].size != other[0].size) return false
    for (i in 0 until this.size) {
        for (j in 0 until this[0].size) if (!(this[i][j] teq other[i][j])) return false
    }
    return true
}

fun Matrix.isHermitian() = this teq this.conjTranspose()

fun Matrix.isNormal(): Boolean {
    val ct = this.conjTranspose()
    return (this * ct) teq (ct * this)
}

fun Matrix.isUnitary(): Boolean {
    val ct = this.conjTranspose()
    val prod = this * ct
    val ident = identityMatrix(prod.size)
    val prod2 = ct * this
    return (prod teq ident) && (prod2 teq ident)
}

fun Matrix.print() {
    val fields = this.map { row -> row.map { it.toString() } }
    val width = fields.maxOf { row -> row.maxOf { it.length } }
    for (row in fields) println(row.joinToString(", ") { it.padStart(width) })
}

fun identityMatrix(n: Int): Matrix {
    require(n >= 1)
    val ident = Matrix(n) { Vector(n) { C(0.0, 0.0) } }
    for (i in 0 until n) ident[i][i] = C(1.0, 0.0)
    return ident
}

fun yn(b: Boolean) = if (b) "True" else "False"

fun main(args: Array<String>) {
    System.setOut(PrintStream(System.out, true, "UTF-8"))
    val x = Math.sqrt(2.0) / 2.0
    val matrices = arrayOf(
        arrayOf(
            arrayOf(C(3.0,  0.0), C(2.0, 1.0)),
            arrayOf(C(2.0, -1.0), C(1.0, 0.0))
        ),
        arrayOf(
            arrayOf(C(1.0, 0.0), C(1.0, 0.0), C(0.0, 0.0)),
            arrayOf(C(0.0, 0.0), C(1.0, 0.0), C(1.0, 0.0)),
            arrayOf(C(1.0, 0.0), C(0.0, 0.0), C(1.0, 0.0))
        ),
        arrayOf(
            arrayOf(C(x,   0.0), C(x,   0.0), C(0.0, 0.0)),
            arrayOf(C(0.0,  -x), C(0.0,   x), C(0.0, 0.0)),
            arrayOf(C(0.0, 0.0), C(0.0, 0.0), C(0.0, 1.0))
        )
    )

    for (m in matrices) {
        println()
        println("Matrix:")
        m.print()
        val mct = m.conjTranspose()
        println("Its conjugate transpose:")
        mct.print()
        println("Hermitian? ${yn(m.isHermitian())}.")
        println("Normal?    ${yn(m.isNormal())}.")
        println("Unitary?   ${yn(m.isUnitary())}.")
    }
}
