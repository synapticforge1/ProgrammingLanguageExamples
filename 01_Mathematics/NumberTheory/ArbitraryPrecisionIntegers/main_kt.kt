// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared output (main_py.py's line). See ATTRIBUTION.md.
import java.math.BigInteger

fun main() {
    val x = BigInteger.valueOf(5).pow(Math.pow(4.0, 3.0 * 3.0).toInt())
    val y = x.toString()
    val len = y.length
    println("5**4**3**2 = ${y.substring(0, 20)}...${y.substring(len - 20)} and has $len digits")
}
