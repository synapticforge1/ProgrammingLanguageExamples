// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Kotlin has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
class Evaluator(private val s: String, private val a: Int, private val b: Int) {
    private var pos = 0

    private fun peek(): Char {
        while (pos < s.length && s[pos] == ' ') pos++
        return if (pos < s.length) s[pos] else '\u0000'
    }

    private fun unary(): Int {
        val c = peek()
        if (c == '-') {
            pos++
            return -unary()
        }
        if (c in '0'..'9') {
            var n = 0
            while (pos < s.length && s[pos] in '0'..'9') {
                n = n * 10 + (s[pos] - '0')
                pos++
            }
            return n
        }
        if (c in 'a'..'z') {
            val start = pos
            while (pos < s.length && s[pos] in 'a'..'z') pos++
            val name = s.substring(start, pos)
            return when (name) {
                "abs" -> {
                    if (peek() != '(') throw IllegalStateException("expected (")
                    pos++
                    val v = expr()
                    if (peek() != ')') throw IllegalStateException("expected )")
                    pos++
                    kotlin.math.abs(v)
                }
                "a" -> a
                "b" -> b
                else -> throw IllegalStateException("unknown name $name")
            }
        }
        throw IllegalStateException("unexpected character")
    }

    private fun expr(): Int {
        var v = unary()
        while (peek() == '*') {
            pos++
            v *= unary()
        }
        return v
    }

    fun run(): Int {
        val v = expr()
        if (peek() != '\u0000') throw IllegalStateException("trailing input")
        return v
    }
}

fun main() {
    val a = -5
    val b = 7
    println(Evaluator("abs(a * b)", a, b).run())
}
