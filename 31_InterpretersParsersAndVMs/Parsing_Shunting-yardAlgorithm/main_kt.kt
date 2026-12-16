// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
import java.util.Stack

/* To find out the precedence, we take the index of the
   token in the OPS string and divide by 2 (rounding down).
   This will give us: 0, 0, 1, 1, 2 */
const val OPS = "-+/*^"

// the steps: token, action, RPN output, operator stack, notes
val table = mutableListOf(listOf("TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"))

fun row(v: String, action: String, note: String, sb: StringBuilder, s: Stack<Int>) {
    val st = s.joinToString(" ") { if (it == -2) "(" else OPS[it].toString() }
    table.add(listOf(v, action, sb.toString().trim(), st, note))
}

fun infixToPostfix(infix: String): String {
    val sb = StringBuilder()
    val s = Stack<Int>()
    val rx = Regex("""\s""")
    for (token in infix.split(rx)) {
        if (token.isEmpty()) continue
        val c = token[0]
        val idx = OPS.indexOf(c)

        // check for operator
        if (idx != - 1) {
            var v = token
            var note = "Pop ops from stack to output"
            if (s.isEmpty()) {
                s.push(idx)
                row(v, "Push op token to stack", "", sb, s)
            }
            else {
                while (!s.isEmpty()) {
                    val prec2 = s.peek() / 2
                    val prec1 = idx / 2
                    if (prec2 > prec1 || (prec2 == prec1 && c != '^')) {
                        sb.append(OPS[s.pop()]).append(' ')
                        row(v, "(Pop op)", note, sb, s)
                        v = ""
                        note = ""
                    }
                    else break
                }
                s.push(idx)
                row(v, "Push op token to stack", "", sb, s)
            }
        }
        else if (c == '(') {
            s.push(-2)  // -2 stands for '('
            row(token, "Push op token to stack", "", sb, s)
        }
        else if (c == ')') {
            var v = token
            var note = "Pop ops from stack to output"
            // until '(' on stack, pop operators.
            while (s.peek() != -2) {
                sb.append(OPS[s.pop()]).append(' ')
                row(v, "(Pop op)", note, sb, s)
                v = ""
                note = ""
            }
            s.pop()
            row(v, "(Pop & discard \"(\")", note, sb, s)
            row(v, "Discard \")\"", "", sb, s)
        }
        else {
            sb.append(token).append(' ')
            row(token, "Add number to output", "", sb, s)
        }
    }
    var note = "Drain stack to output"
    while (!s.isEmpty()) {
        sb.append(OPS[s.pop()]).append(' ')
        row("", "(Pop op)", note, sb, s)
        note = ""
    }
    return sb.toString()
}

fun main() {
    val infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3"
    println("For infix expression: '$infix'\n")
    val postfix = infixToPostfix(infix)
    val widths = IntArray(5) { i -> table.maxOf { it[i].length } }
    println(table[0].mapIndexed { i, c ->
        val pad = widths[i] - c.length
        " ".repeat(pad / 2) + c + " ".repeat(pad - pad / 2)
    }.joinToString(" "))
    for (r in table.drop(1))
        println(r.mapIndexed { i, c -> c.padEnd(widths[i]) }.joinToString(" "))
    println("\n The final output RPN is: '${postfix.trim()}'")
}
