// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
import java.io.File
import kotlin.system.exitProcess

const val tkEOI = 0; const val tkMul = 1; const val tkDiv = 2; const val tkMod = 3; const val tkAdd = 4
const val tkSub = 5; const val tkNegate = 6; const val tkNot = 7; const val tkLss = 8; const val tkLeq = 9
const val tkGtr = 10; const val tkGeq = 11; const val tkEql = 12; const val tkNeq = 13; const val tkAssign = 14
const val tkAnd = 15; const val tkOr = 16; const val tkIf = 17; const val tkElse = 18; const val tkWhile = 19
const val tkPrint = 20; const val tkPutc = 21; const val tkLparen = 22; const val tkRparen = 23
const val tkLbrace = 24; const val tkRbrace = 25; const val tkSemi = 26; const val tkComma = 27
const val tkIdent = 28; const val tkInteger = 29; const val tkString = 30

const val ndIdent = 0; const val ndString = 1; const val ndInteger = 2; const val ndSequence = 3; const val ndIf = 4
const val ndPrtc = 5; const val ndPrts = 6; const val ndPrti = 7; const val ndWhile = 8; const val ndAssign = 9
const val ndNegate = 10; const val ndNot = 11

val TOKEN_NAMES = listOf("End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract", "Op_negate",
    "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal", "Op_equal", "Op_notequal", "Op_assign",
    "Op_and", "Op_or", "Keyword_if", "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen",
    "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier", "Integer", "String")

val NODE_NAMES = listOf("Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While", "Assign",
    "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual",
    "Equal", "NotEqual", "And", "Or")

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
val PRECEDENCE = intArrayOf(-1, 13, 13, 13, 12, 12, 14, 14, 10, 10, 10, 10, 9, 9, -1, 5, 4,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1)
// node type made for each binary operator token
val BINARY_NODE = intArrayOf(-1, 12, 13, 14, 15, 16, -1, -1, 17, 18, 19, 20, 21, 22, -1, 23, 24)

fun isBinary(t: Int) = PRECEDENCE[t] in 4..13

class Token(val tok: Int, val errLn: Int, val errCol: Int, val text: String)

class Tree(val nodeType: Int, val left: Tree?, val right: Tree?, val value: String)

val tokens = ArrayList<Token>()
var pos = 0
var token = Token(tkEOI, 0, 0, "")

fun reportError(line: Int, col: Int, msg: String): Nothing {
    System.err.println("($line, $col) error : $msg")
    exitProcess(1)
}

fun loadTokens(text: String) {
    val re = Regex("""^\s*(\d+)\s+(\d+)\s+(\S+)\s*(.*)$""")
    for (raw in text.split("\n")) {
        val line = raw.trimEnd()
        if (line.isBlank()) continue
        val m = re.find(line) ?: reportError(0, 0, "Bad line $line")
        val tok = TOKEN_NAMES.indexOf(m.groupValues[3])
        if (tok < 0) reportError(0, 0, "Unknown token ${m.groupValues[3]}")
        tokens.add(Token(tok, m.groupValues[1].toInt(), m.groupValues[2].toInt(), m.groupValues[4]))
    }
}

fun getTok() {
    token = if (pos < tokens.size) tokens[pos++] else Token(tkEOI, 0, 0, "")
}

fun makeNode(type: Int, left: Tree?, right: Tree? = null) = Tree(type, left, right, "")
fun makeLeaf(type: Int, value: String) = Tree(type, null, null, value)

fun expect(msg: String, s: Int) {
    if (token.tok == s) {
        getTok()
        return
    }
    reportError(token.errLn, token.errCol, "$msg: Expecting '${TOKEN_NAMES[s]}', found '${TOKEN_NAMES[token.tok]}'")
}

fun expr(p: Int): Tree? {
    var x: Tree? = null
    when (token.tok) {
        tkLparen -> x = parenExpr()
        tkSub, tkAdd -> {
            val op = token.tok
            getTok()
            val node = expr(PRECEDENCE[tkNegate])
            x = if (op == tkSub) makeNode(ndNegate, node) else node
        }
        tkNot -> {
            getTok()
            x = makeNode(ndNot, expr(PRECEDENCE[tkNot]))
        }
        tkIdent -> {
            x = makeLeaf(ndIdent, token.text)
            getTok()
        }
        tkInteger -> {
            x = makeLeaf(ndInteger, token.text)
            getTok()
        }
        else -> reportError(token.errLn, token.errCol, "Expecting a primary, found: ${TOKEN_NAMES[token.tok]}")
    }
    while (isBinary(token.tok) && PRECEDENCE[token.tok] >= p) {
        val op = token.tok
        getTok()
        val node = expr(PRECEDENCE[op] + 1)
        x = makeNode(BINARY_NODE[op], x, node)
    }
    return x
}

fun parenExpr(): Tree? {
    expect("parenExpr", tkLparen)
    val t = expr(0)
    expect("parenExpr", tkRparen)
    return t
}

fun stmt(): Tree? {
    var t: Tree? = null
    when (token.tok) {
        tkIf -> {
            getTok()
            val e = parenExpr()
            val s = stmt()
            var s2: Tree? = null
            if (token.tok == tkElse) {
                getTok()
                s2 = stmt()
            }
            t = makeNode(ndIf, e, makeNode(ndIf, s, s2))
        }
        tkPutc -> {
            getTok()
            val e = parenExpr()
            t = makeNode(ndPrtc, e)
            expect("Putc", tkSemi)
        }
        tkPrint -> {
            getTok()
            expect("Print", tkLparen)
            while (true) {
                val e: Tree?
                if (token.tok == tkString) {
                    e = makeNode(ndPrts, makeLeaf(ndString, token.text))
                    getTok()
                } else {
                    e = makeNode(ndPrti, expr(0))
                }
                t = makeNode(ndSequence, t, e)
                if (token.tok != tkComma) break
                getTok()
            }
            expect("Print", tkRparen)
            expect("Print", tkSemi)
        }
        tkSemi -> getTok()
        tkIdent -> {
            val v = makeLeaf(ndIdent, token.text)
            getTok()
            expect("assign", tkAssign)
            val e = expr(0)
            t = makeNode(ndAssign, v, e)
            expect("assign", tkSemi)
        }
        tkWhile -> {
            getTok()
            val e = parenExpr()
            val s = stmt()
            t = makeNode(ndWhile, e, s)
        }
        tkLbrace -> {
            getTok()
            while (token.tok != tkRbrace && token.tok != tkEOI) {
                t = makeNode(ndSequence, t, stmt())
            }
            expect("Lbrace", tkRbrace)
        }
        tkEOI -> {}
        else -> reportError(token.errLn, token.errCol, "expecting start of statement, found '${TOKEN_NAMES[token.tok]}'")
    }
    return t
}

fun parse(): Tree? {
    var t: Tree? = null
    getTok()
    do {
        t = makeNode(ndSequence, t, stmt())
    } while (token.tok != tkEOI)
    return t
}

fun prtAst(t: Tree?, out: StringBuilder) {
    if (t == null) {
        out.append(";\n")
    } else if (t.nodeType == ndIdent || t.nodeType == ndInteger || t.nodeType == ndString) {
        out.append(NODE_NAMES[t.nodeType].padEnd(14)).append(t.value).append("\n")
    } else {
        out.append(NODE_NAMES[t.nodeType]).append("\n")
        prtAst(t.left, out)
        prtAst(t.right, out)
    }
}

fun main(args: Array<String>) {
    val inName = if (args.isNotEmpty()) args[0] else "rsc/input.txt"
    loadTokens(File(inName).readText())
    val out = StringBuilder()
    prtAst(parse(), out)
    print(out)
}
