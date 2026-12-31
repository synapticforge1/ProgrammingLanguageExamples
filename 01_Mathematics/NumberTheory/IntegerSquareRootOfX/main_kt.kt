// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (the last column starts three spaces after the power, and Locale.ROOT fixes the comma format). See ATTRIBUTION.md.
import java.math.BigInteger
import java.util.Locale

fun isqrt(x: BigInteger): BigInteger {
    if (x < BigInteger.ZERO) {
        throw IllegalArgumentException("Argument cannot be negative")
    }
    var q = BigInteger.ONE
    while (q <= x) {
        q = q.shiftLeft(2)
    }
    var z = x
    var r = BigInteger.ZERO
    while (q > BigInteger.ONE) {
        q = q.shiftRight(2)
        var t = z
        t -= r
        t -= q
        r = r.shiftRight(1)
        if (t >= BigInteger.ZERO) {
            z = t
            r += q
        }
    }
    return r
}

fun main() {
    println("The integer square root of integers from 0 to 65 are:")
    for (i in 0..65) {
        print("${isqrt(BigInteger.valueOf(i.toLong()))} ")
    }
    println()

    println("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:")
    println("power                                    7 ^ power                                                 integer square root")
    println("----- --------------------------------------------------------------------------------- -----------------------------------------")
    var pow7 = BigInteger.valueOf(7)
    val bi49 = BigInteger.valueOf(49)
    for (i in (1..73).step(2)) {
        println(String.format(Locale.ROOT, "%2d %,84d   %,41d", i, pow7, isqrt(pow7)))
        pow7 *= bi49
    }
}
