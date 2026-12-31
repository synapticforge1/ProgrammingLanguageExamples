// Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The bank rounds every step to 500 digits, half even, as Python's decimal context does (see main_py.py).
import java.math.*
import java.util.Locale

const val LIMIT = 100

val con480  = MathContext(480)
val con500  = MathContext(500, RoundingMode.HALF_EVEN)
val bigTwo =  BigDecimal(2)
val bigE    = BigDecimal("2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351")

fun fixed16(x: BigDecimal): String = String.format(Locale.ROOT, "%.16f", x)

fun bank(years: Int): BigDecimal {
    var balance = bigE.subtract(BigDecimal.ONE, con500)
    for (year in 1..years) {
        balance = balance.multiply(BigDecimal(year), con500).subtract(BigDecimal.ONE, con500)
    }
    return balance
}

fun main() {
    // v(n) sequence task
    val c1 = BigDecimal(111)
    val c2 = BigDecimal(1130)
    val c3 = BigDecimal(3000)
    var v1 = bigTwo
    var v2 = BigDecimal(-4)
    var v3:  BigDecimal
    val shown = setOf(3, 4, 5, 6, 7, 8, 20, 30, 50, 100)
    for (i in 3 .. LIMIT) {
        v3 = c1 - c2.divide(v2, con480) + c3.divide(v2 * v1, con480)
        if (i in shown) println("${"%4d".format(i)} -> ${fixed16(v3)}")
        v1 = v2
        v2 = v3
    }
    println()

    // Chaotic Building Society task
    println("Bank balance after 25 years =  ${fixed16(bank(25))}")
    println()
    for (year in 200..255 step 5) println("$year -> ${fixed16(bank(year))}")
    println()

    // Siegfried Rump task
    val a  = BigDecimal(77617)
    val b  = BigDecimal(33096)
    val c4 = BigDecimal("333.75")
    val c5 = BigDecimal(11)
    val c6 = BigDecimal(121)
    val c7 = BigDecimal("5.5")
    var f  = c4 * b.pow(6, con480) + c7 * b.pow(8, con480) + a.divide(bigTwo * b, con480)
    val c8 = c5 * a.pow(2, con480) * b.pow(2, con480) - b.pow(6, con480) - c6 * b.pow(4, con480) - bigTwo
    f += c8 * a.pow(2, con480)
    println("rump(77617, 33096) =  ${fixed16(f)}")
}
