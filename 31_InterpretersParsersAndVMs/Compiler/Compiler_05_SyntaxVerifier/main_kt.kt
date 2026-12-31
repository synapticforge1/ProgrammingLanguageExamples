// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from args[0] when given, otherwise rsc/input.txt; an exception replaces C's longjmp.
import java.io.File

class Failed : RuntimeException(null, null, false, false)

var src = "" // the statement being checked
var pos = 0   // current position in it

fun ch(i: Int): Char = if (i < src.length) src[i] else '\u0000'
fun isSpace(c: Char) = c == ' ' || (c in '\t'..'\r')
fun isDigit(c: Char) = c in '0'..'9'
fun isAlpha(c: Char) = c in 'a'..'z' || c in 'A'..'Z'
fun isAlnum(c: Char) = isDigit(c) || isAlpha(c)

fun at(c: Char): Boolean {
    if (ch(pos) == c) { pos++; return true }
    return false
}

fun test(s: String) = src.startsWith(s, pos) && !isAlnum(ch(pos + s.length)) && ch(pos + s.length) != '_'

fun isWord(s: String): Boolean {
    if (test(s)) { pos += s.length; return true }
    return false
}

fun error(message: String): Nothing {
    print("false  " + src + "\n" + " ".repeat(pos + 7) + "^ " + message + "\n")
    throw Failed()
}

fun skipSpace() { while (isSpace(ch(pos))) pos++ }

fun expr(level: Int) {
    skipSpace()
    if (at('(')) {
        expr(0)
        if (!at(')')) error("missing close paren")
    } else if (level <= 4 && isWord("not")) {
        expr(6)
    } else if (test("or") || test("and") || test("not")) {
        error("expected a primary, found an operator")
    } else if (isDigit(ch(pos))) {
        while (isDigit(ch(pos))) pos++
    } else if (isAlpha(ch(pos))) {
        while (isAlnum(ch(pos)) || ch(pos) == '_') pos++
    } else {
        error("expected a primary")
    }

    while (true) { // then look for zero or more valid following operators
        skipSpace()
        if (level <= 2 && isWord("or")) expr(3)
        else if (level <= 3 && isWord("and")) expr(4)
        else if (level <= 4 && (at('=') || at('<'))) expr(5)
        else if (level == 5 && (ch(pos) == '=' || ch(pos) == '<')) error("non-associative")
        else if (level <= 6 && (at('+') || at('-'))) expr(7)
        else if (level <= 7 && (at('*') || at('/'))) expr(8)
        else break
    }
}

fun parse(source: String) {
    src = source
    pos = 0
    try {
        expr(0)
        if (pos < src.length) error("unexpected character following valid parse")
        print(" true  " + src + "\n")
    } catch (e: Failed) {
    }
}

fun main(args: Array<String>) {
    val path = if (args.isNotEmpty()) args[0] else "rsc/input.txt"
    for (raw in File(path).readText().split("\n")) {
        val line = raw.trimEnd('\r')
        if (line.isNotEmpty()) parse(line)
    }
    System.out.flush()
}
