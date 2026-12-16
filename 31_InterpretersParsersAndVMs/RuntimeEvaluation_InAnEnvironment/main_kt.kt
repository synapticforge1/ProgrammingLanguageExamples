// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (the Rosetta Code Kotlin solution is Kotlin/JS only and calls a JavaScript eval). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Kotlin on the JVM has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
class Parser(private val s: String, private val env: Map<String, Long>) {
    private var pos = 0

    fun run(): Long {
        val v = parsePower()
        skip()
        if (pos != s.length) throw IllegalStateException("trailing input")
        return v
    }

    private fun skip() {
        while (pos < s.length && s[pos] == ' ') pos++
    }

    private fun parseAtom(): Long {
        skip()
        if (pos < s.length && s[pos].isDigit()) {
            var v = 0L
            while (pos < s.length && s[pos].isDigit()) v = v * 10 + (s[pos++] - '0')
            return v
        }
        if (pos < s.length && (s[pos].isLetter() || s[pos] == '_')) {
            val start = pos
            while (pos < s.length && (s[pos].isLetterOrDigit() || s[pos] == '_')) pos++
            return env[s.substring(start, pos)] ?: throw IllegalStateException("unbound name")
        }
        if (pos < s.length && s[pos] == '(') {
            pos++
            val v = parsePower()
            skip()
            if (pos >= s.length || s[pos] != ')') throw IllegalStateException("expected )")
            pos++
            return v
        }
        throw IllegalStateException("syntax error")
    }

    // power := atom [ "**" power ]   (right associative)
    private fun parsePower(): Long {
        val base = parseAtom()
        skip()
        if (s.startsWith("**", pos)) {
            pos += 2
            val e = parsePower()
            var r = 1L
            for (i in 0 until e) r *= base
            return r
        }
        return base
    }
}

fun evalIn(code: String, env: Map<String, Long>): Long = Parser(code, env).run()

fun evalWithX(code: String, a: Long, b: Long): Long =
    evalIn(code, mapOf("x" to b)) - evalIn(code, mapOf("x" to a))

fun main() {
    println(evalWithX("2 ** x", 3, 5))
}
