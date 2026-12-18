// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Written for this collection from main_java.java (the Rosetta Code Kotlin solution uses the JSON object of Kotlin/JS, which does not exist on the JVM, so a small parser and writer are hand-made). Task text: GFDL 1.3. See ATTRIBUTION.md.

// A JSON object is a LinkedHashMap, an array a MutableList, numbers are Long or Double.
class JsonParser(private val s: String) {
    private var pos = 0

    private fun ws() {
        while (pos < s.length && s[pos].isWhitespace()) pos++
    }

    private fun parseString(): String {
        val sb = StringBuilder()
        pos++ // opening quote
        while (s[pos] != '"') {
            var c = s[pos++]
            if (c == '\\') {
                c = s[pos++]
                when (c) {
                    'n' -> sb.append('\n')
                    't' -> sb.append('\t')
                    'r' -> sb.append('\r')
                    'b' -> sb.append('\b')
                    'u' -> { sb.append(s.substring(pos, pos + 4).toInt(16).toChar()); pos += 4 }
                    else -> sb.append(c)
                }
            } else {
                sb.append(c)
            }
        }
        pos++ // closing quote
        return sb.toString()
    }

    fun parseValue(): Any? {
        ws()
        val c = s[pos]
        if (c == '{') {
            val obj = LinkedHashMap<String, Any?>()
            pos++
            ws()
            if (s[pos] == '}') { pos++; return obj }
            while (true) {
                ws()
                val key = parseString()
                ws()
                pos++ // ':'
                obj[key] = parseValue()
                ws()
                if (s[pos++] == '}') return obj
            }
        } else if (c == '[') {
            val arr = mutableListOf<Any?>()
            pos++
            ws()
            if (s[pos] == ']') { pos++; return arr }
            while (true) {
                arr.add(parseValue())
                ws()
                if (s[pos++] == ']') return arr
            }
        } else if (c == '"') {
            return parseString()
        } else if (s.startsWith("true", pos)) {
            pos += 4
            return true
        } else if (s.startsWith("false", pos)) {
            pos += 5
            return false
        } else if (s.startsWith("null", pos)) {
            pos += 4
            return null
        }
        val start = pos
        while (pos < s.length && "+-0123456789.eE".indexOf(s[pos]) >= 0) pos++
        val t = s.substring(start, pos)
        return t.toLongOrNull() ?: t.toDouble()
    }
}

fun toJson(x: Any?): String = when (x) {
    null -> "null"
    is String -> "\"" + x.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n")
        .replace("\t", "\\t").replace("\r", "\\r") + "\""
    is Map<*, *> -> x.entries.joinToString(",", "{", "}") { toJson(it.key) + ":" + toJson(it.value) }
    is List<*> -> x.joinToString(",", "[", "]") { toJson(it) }
    else -> x.toString()
}

fun main() {
    val sample = linkedMapOf<String, Any?>("blue" to listOf(1, 2), "ocean" to "water")
    println(toJson(sample))

    val data = JsonParser("""{ "foo": 1, "bar": [10, "apples"] }""").parseValue() as Map<*, *>
    println("foo = " + data["foo"])
    println("bar = " + toJson(data["bar"]))
}
