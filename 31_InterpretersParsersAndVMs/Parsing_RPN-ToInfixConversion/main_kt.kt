// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and output format (per-token trace in main_py's format, D56). See ATTRIBUTION.md.
class Expression(var ex: String, val op: String = "", val prec: Int = 3) {
    var rep: String = "'$ex'"


    constructor(e1: String, e2: String, o: String) :
        this("$e1 $o $e2", o, OPS.indexOf(o) / 2)

    override fun toString() = ex

    companion object {
        const val OPS = "-+/*^"
    }
}

fun postfixToInfix(postfix: String): String {
    val expr = java.util.Stack<Expression>()
    val rx = Regex("""\s+""")
    println("TOKEN  STACK")
    for (token in postfix.split(rx)) {
        val c = token[0]
        val idx = Expression.OPS.indexOf(c)
        if (idx != -1 && token.length == 1) {
            val r = expr.pop()
            val l = expr.pop()
            val opPrec = idx / 2
            if (l.prec < opPrec || (l.prec == opPrec && c == '^')) {
                l.ex = "(${l.ex})"
            }
            if (r.prec < opPrec || (r.prec == opPrec && c != '^')) {
                r.ex = "(${r.ex})"
            }
            val n = Expression(l.ex, r.ex, token)
            n.rep = "Node(${r.rep},'$token',${l.rep})"
            expr.push(n)
        }
        else {
            expr.push(Expression(token))
        }
        println(token.padEnd(7) + "[" + expr.joinToString(", ") { it.rep } + "]")
    }
    return expr.peek().ex
}

fun main() {
    val es = listOf(
        "3 4 2 * 1 5 - 2 3 ^ ^ / +",
        "1 2 + 3 4 + ^ 5 6 + ^"
    )
    for ((i, e) in es.withIndex()) {
        if (i > 0) println()
        val result = postfixToInfix(e)
        println("Input:  $e")
        println("Output: $result")
    }
}
