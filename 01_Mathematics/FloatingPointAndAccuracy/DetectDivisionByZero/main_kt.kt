// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared output. See ATTRIBUTION.md.
fun divideByZero(x: Int, y: Int): Boolean =
    try {
        x / y
        false
    } catch (e: ArithmeticException) {
        true
    }

fun main() {
    for ((x, y) in listOf(0 to 40, 40 to 0)) {
        if (divideByZero(x, y)) {
            println("Attempt to divide by zero")
        } else {
            println(x.toDouble() / y.toDouble())
        }
    }
}
