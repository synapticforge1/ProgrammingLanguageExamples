// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The stack is printed as main_py does: a list of floats in Python's repr (BigDecimal.toPlainString avoids
// Double.toString's exponent form for 0.0001220703125).
import java.math.BigDecimal

fun repr(d: Double): String = BigDecimal(d.toString()).toPlainString()

fun rpnCalculate(expr: String) {
    if (expr.isEmpty()) throw IllegalArgumentException("Expresssion cannot be empty")
    val tokens = expr.split(' ').filter { it != "" }
    val stack = mutableListOf<Double>()
    for (token in tokens) {
        val d = token.toDoubleOrNull()
        if (d != null) {
            stack.add(d)
        }
        else if ((token.length > 1) || (token !in "+-*/^")) {
            throw IllegalArgumentException("$token is not a valid token")
        }
        else if (stack.size < 2) {
            throw IllegalArgumentException("Stack contains too few operands")
        }
        else {
            val d1 = stack.removeAt(stack.lastIndex)
            val d2 = stack.removeAt(stack.lastIndex)
            stack.add(when (token) {
                "+"  -> d2 + d1
                "-"  -> d2 - d1
                "*"  -> d2 * d1
                "/"  -> d2 / d1
                else -> Math.pow(d2, d1)  
            })
        }
        println("$token [" + stack.joinToString(", ") { repr(it) } + "]")
    }
}

fun main() {
    val expr = "3 4 2 * 1 5 - 2 3 ^ ^ / +"
    rpnCalculate(expr)
}
