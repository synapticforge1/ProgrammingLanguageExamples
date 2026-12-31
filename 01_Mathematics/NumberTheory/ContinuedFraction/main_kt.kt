// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the RC code used doubles (17 digits); the shared output has 50 decimals, so the fraction is held exactly as P/Q
// (the backward loop temp = b / (a + temp) becomes P, Q = b*Q, a*Q + P with BigInteger) and the 50 digits come from one long division, rounded half to even.
import java.io.PrintStream
import java.math.BigInteger

fun calc(f: (Int) -> Pair<Int, Int>, n: Int): String {
    var p = BigInteger.ZERO
    var q = BigInteger.ONE
    for (ni in n downTo 1) {
        val (a, b) = f(ni)
        val np = BigInteger.valueOf(b.toLong()).multiply(q)
        q = BigInteger.valueOf(a.toLong()).multiply(q).add(p)
        p = np
    }
    val r = BigInteger.valueOf(f(0).first.toLong()).multiply(q).add(p)
    val dr = r.multiply(BigInteger.TEN.pow(50)).divideAndRemainder(q)
    var quo = dr[0]
    val c = dr[1].shiftLeft(1).compareTo(q)
    if (c > 0 || (c == 0 && quo.testBit(0))) quo = quo.add(BigInteger.ONE)
    val s = quo.toString().padStart(51, '0')
    return s.substring(0, s.length - 50) + "." + s.substring(s.length - 50)
}

fun main() {
    System.setOut(PrintStream(System.out, true, "UTF-8"))
    val fs = listOf<(Int) -> Pair<Int, Int>>(
        { n -> Pair(if (n > 0) 2 else 1, 1) },
        { n -> Pair(if (n > 0) n else 2, if (n > 1) n - 1 else 1) },
        { n -> Pair(if (n > 0) 6 else 3, (2 * n - 1) * (2 * n - 1)) })
    val names = listOf("sqrt(2) ~ ", "e       ~ ", "pi      ~ ")
    for (i in 0 until 3) println(names[i] + calc(fs[i], 200))
}
