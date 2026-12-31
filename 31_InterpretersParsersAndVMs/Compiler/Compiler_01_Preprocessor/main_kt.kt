// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
import java.io.File
import kotlin.system.exitProcess

const val MAX_INCLUDE_DEPTH = 5
val constants = HashMap<String, String>()
val macroParams = HashMap<String, List<String>>()
val macroExpr = HashMap<String, String>()
val out = StringBuilder()

fun isWord(c: Char) = (c in 'a'..'z') || (c in 'A'..'Z') || (c in '0'..'9') || c == '_'
fun isIdentStart(c: Char) = (c in 'a'..'z') || (c in 'A'..'Z') || c == '_'
fun isParamChar(c: Char) = isWord(c) || c == '.' || c == ',' || c == ' ' || c == '\t'

fun fail(message: String): Nothing {
    System.err.println(message)
    exitProcess(1)
}

// #include "file" -> file name, or null
fun matchInclude(line: String): String? {
    if (!line.startsWith("#include")) return null
    var i = 8
    if (i >= line.length || (line[i] != ' ' && line[i] != '\t')) return null
    while (i < line.length && (line[i] == ' ' || line[i] == '\t')) i++
    if (i >= line.length || line[i] != '"') return null
    i++
    val b = i
    if (i >= line.length || !isIdentStart(line[i])) return null
    while (i < line.length && (isWord(line[i]) || line[i] == '.' || line[i] == '/')) i++
    if (i >= line.length || line[i] != '"') return null
    val name = line.substring(b, i)
    i++
    while (i < line.length && (line[i] == ' ' || line[i] == '\t')) i++
    return if (i == line.length) name else null
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR -> (name, params or null, expr), or null
fun matchDefine(line: String): Triple<String, String?, String>? {
    if (!line.startsWith("#define")) return null
    var i = 7
    val n = line.length
    if (i >= n || (line[i] != ' ' && line[i] != '\t')) return null
    while (i < n && (line[i] == ' ' || line[i] == '\t')) i++
    if (i >= n || !isIdentStart(line[i])) return null
    val b = i
    while (i < n && isWord(line[i])) i++
    val name = line.substring(b, i)
    var params: String? = null
    if (i < n && line[i] == '(') {
        i++
        val pb = i
        while (i < n && isParamChar(line[i])) i++
        if (i >= n || line[i] != ')') return null
        params = line.substring(pb, i)
        i++
    }
    if (i >= n || line[i] != ' ') return null
    while (i < n && line[i] == ' ') i++
    return Triple(name, params, line.substring(i))
}

fun parseParameters(params: String): List<String> = params.split(",").map { it.trim() }

// Replaces whole words by f(word), or keeps the word when f gives null.
fun mapWords(text: String, f: (String) -> String?): String {
    val res = StringBuilder()
    var i = 0
    while (i < text.length) {
        if (isWord(text[i])) {
            var j = i
            while (j < text.length && isWord(text[j])) j++
            val w = text.substring(i, j)
            res.append(f(w) ?: w)
            i = j
        } else {
            res.append(text[i++])
        }
    }
    return res.toString()
}

fun expandCall(name: String, paramText: String, original: String): String {
    val args = parseParameters(paramText)
    val params = macroParams[name]
    if (params == null || args.size != params.size) return original
    val body = mapWords(macroExpr[name]!!) { w ->
        val k = params.lastIndexOf(w)
        if (k >= 0) args[k] else null
    }
    return mapWords(body) { w -> constants[w] }
}

fun expandLiteral(text: String): String {
    val res = StringBuilder()
    val n = text.length
    var i = 0
    while (i < n) {
        if (text[i] == '#') {
            var j = i + 1
            if (j < n && isIdentStart(text[j])) {
                while (j < n && isWord(text[j])) j++
                val name = text.substring(i + 1, j)
                if (j < n && text[j] == '(') {
                    j++
                    val b = j
                    while (j < n && isParamChar(text[j])) j++
                    if (j + 1 < n && text[j] == ')' && text[j + 1] == '#') {
                        res.append(expandCall(name, text.substring(b, j), text.substring(i, j + 2)))
                        i = j + 2
                        continue
                    }
                }
            }
            res.append('#')
            i++
        } else {
            res.append(text[i++])
        }
    }
    return res.toString()
}

fun preprocess(source: String, depth: Int) {
    val lines = source.split("\n").toMutableList()
    val endsWithNewline = source.endsWith("\n")
    if (lines.last().isEmpty()) lines.removeAt(lines.size - 1)
    for ((n, line) in lines.withIndex()) {
        val inc = matchInclude(line)
        if (inc != null) {
            if (depth + 1 > MAX_INCLUDE_DEPTH) fail("maximum include depth reached")
            preprocess(File(inc).readText(), depth + 1)
            continue
        }
        val def = matchDefine(line)
        if (def != null) {
            val (name, params, expr) = def
            if (params == null) {
                if (constants.containsKey(name)) fail("illegal constant redefinition '$name'")
                constants[name] = expr
            } else {
                if (macroParams.containsKey(name)) fail("illegal macro redefinition '$name'")
                macroParams[name] = parseParameters(params)
                macroExpr[name] = expr
            }
            continue
        }
        out.append(expandLiteral(line))
        if (n < lines.size - 1 || endsWithNewline) out.append('\n')
    }
}

fun main(args: Array<String>) {
    val infile = if (args.isNotEmpty()) args[0] else "rsc/input.txt"
    preprocess(File(infile).readText(), 0)
    print(out)
    System.out.flush()
}
