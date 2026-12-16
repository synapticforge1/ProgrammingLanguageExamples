// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The reader turns the text into a token list shaped like a nested list; reprList() shows it as Python prints it.

fun String.parseSExpr(): List<String>? {
    val r = Regex("""\s*("[^"]*"|\(|\)|"|[^\s()"]+)""")
    val t = r.findAll(this).map { it.value }.toMutableList()
    if (t.size == 0) return null
    var o = false
    var c = 0
    for (i in t.size - 1 downTo 0) {
        val ti = t[i].trim()
        val nd = ti.toDoubleOrNull()
        if (ti == "\"") return null
        if (ti == "(") {
            t[i] = "["
            c++
        }
        else if (ti == ")") {
            t[i] = "]"
            c--
        }
        else if (nd != null) {
             val ni = ti.toIntOrNull()
             if (ni != null) t[i] = ni.toString()
             else t[i] = nd.toString()
        }
        else if (ti.startsWith("\"")) { // escape embedded double quotes
             var temp = ti.drop(1).dropLast(1)
             t[i] = "\"" + temp.replace("\"", "\\\"") + "\""
        }
        else t[i] = ti // a symbol: drop the white space the regex kept in front of it
        if (i > 0 && t[i] != "]" && t[i - 1].trim() != "(") t.add(i, ", ")
        if (c == 0) {
            if (!o) o = true else return null
        }
    }
    return if (c != 0) null else t
}

fun MutableList<String>.toSExpr(): String {
    for (i in 0 until this.size) {
        this[i] = when (this[i]) {
            "["  -> "("
            "]"  -> ")"
            ", " -> " "
            else ->  {
                if (this[i].startsWith("\"")) { // unescape embedded quotes
                    var temp = this[i].drop(1).dropLast(1)
                    "\"" + temp.replace("\\\"", "\"") + "\""
                }
                else this[i]
            }
        }
    }
    return this.joinToString("")
}

// Python's repr of the parsed list: strings and symbols in single quotes, numbers bare.
fun List<String>.reprList(): String = this.joinToString("") { t ->
    when {
        t == "[" || t == "]" || t == ", " -> t
        t.startsWith("\"") -> "'" + t.drop(1).dropLast(1) + "'"
        t.toDoubleOrNull() != null -> t
        else -> "'$t'"
    }
}

fun main() {
    val str = " ( ( data \"quoted data\" 123 4.5)\n" +
              "         (data (123 (4.5) \"(more\" \"data)\")))"
    println("Input S-expression: '" + str.replace("\n", "\\n") + "'")
    val tokens = str.parseSExpr()
    if (tokens == null)
        println("Invalid s-expr!")
    else {
        println("\nParsed to Python: " + tokens.reprList())
        val tokens2 = tokens.toMutableList()
        println("\nThen back to: '" + tokens2.toSExpr() + "'")
    }
}
