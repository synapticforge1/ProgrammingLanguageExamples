// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the infix expressions are read from stdin with the shared prompt (an empty line or end of input ends the loop) and converted to the RC code's postfix form by toPostfix(), which is new; the table prints in the shared format (0 and 1, " : "); toUpperCase() is no longer needed.

import java.util.Stack

class Variable(val name: Char, var value: Boolean = false)

lateinit var expr: String
var variables = mutableListOf<Variable>()

fun Char.isOperator() = this in "&|!^"

fun Char.isVariable() = this in variables.map { it.name }

fun evalExpression(): Boolean {
    val stack = Stack<Boolean>()

    for (e in expr) {
        stack.push(
            if (e == 'T')
                true
            else if (e == 'F')
                false
            else if (e.isVariable())
                variables.single { it.name == e }.value
            else when (e) {
                '&'   -> stack.pop() and stack.pop()
                '|'   -> stack.pop() or  stack.pop()
                '!'   -> !stack.pop()
                '^'   -> stack.pop() xor stack.pop()
                else  -> throw RuntimeException("Non-conformant character '$e' in expression")
            }
        )
    }

    require(stack.size == 1)
    return stack.peek()
}

fun setVariables(pos: Int) {
    require(pos <= variables.size)
    if (pos == variables.size) {
        val vs = variables.map { if (it.value) "1" else "0" }.joinToString(" ")
        val es = if (evalExpression()) "1" else "0"
        return println("$vs : $es")
    }
    variables[pos].value = false
    setVariables(pos + 1)
    variables[pos].value = true
    setVariables(pos + 1)
}

fun prec(c: Char) = when (c) { '&' -> 3; '^' -> 2; else -> 1 }

// new: converts infix (& binds tighter than ^, ^ tighter than |) to the postfix text the RC code evaluates
fun toPostfix(src: String): String {
    val out = StringBuilder()
    val ops = Stack<Char>()
    for (c in src) {
        if (c == ' ') continue
        if (c == '(') ops.push(c)
        else if (c == ')') {
            while (ops.peek() != '(') out.append(ops.pop())
            ops.pop()
        } else if (c.isOperator()) {
            while (!ops.isEmpty() && ops.peek() != '(' && prec(ops.peek()) >= prec(c)) out.append(ops.pop())
            ops.push(c)
        } else out.append(c)
    }
    while (!ops.isEmpty()) out.append(ops.pop())
    return out.toString()
}

fun main() {
    while (true) {
        print("\nBoolean expression: ")
        val text = (readLine() ?: "").trim()
        if (text == "") break
        expr = toPostfix(text)
        variables.clear()
        for (e in expr) {
            if (!e.isOperator() && e !in "TF" && !e.isVariable()) variables.add(Variable(e))
        }
        val vs = variables.map { it.name }.joinToString(" ")
        println("\n$vs : $text")
        setVariables(0)
    }
    println("\nThank you")
}
