// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.File
import kotlin.system.exitProcess

const val ND_IDENT = 0
const val ND_STRING = 1
const val ND_INTEGER = 2
const val ND_SEQUENCE = 3
const val ND_IF = 4
const val ND_PRTC = 5
const val ND_PRTS = 6
const val ND_PRTI = 7
const val ND_WHILE = 8
const val ND_ASSIGN = 9
const val ND_NEGATE = 10
const val ND_NOT = 11
const val ND_MUL = 12
const val ND_DIV = 13
const val ND_MOD = 14
const val ND_ADD = 15
const val ND_SUB = 16
const val ND_LSS = 17
const val ND_LEQ = 18
const val ND_GTR = 19
const val ND_GEQ = 20
const val ND_EQL = 21
const val ND_NEQ = 22
const val ND_AND = 23
const val ND_OR = 24

const val FETCH = 0
const val STORE = 1
const val PUSH = 2
const val ADD = 3
const val HALT = 23
const val JMP = 18
const val JZ = 19
const val PRTC = 20
const val PRTS = 21
const val PRTI = 22

val allSyms = mapOf(
    "Identifier" to ND_IDENT, "String" to ND_STRING, "Integer" to ND_INTEGER,
    "Sequence" to ND_SEQUENCE, "If" to ND_IF, "Prtc" to ND_PRTC, "Prts" to ND_PRTS,
    "Prti" to ND_PRTI, "While" to ND_WHILE, "Assign" to ND_ASSIGN, "Negate" to ND_NEGATE,
    "Not" to ND_NOT, "Multiply" to ND_MUL, "Divide" to ND_DIV, "Mod" to ND_MOD,
    "Add" to ND_ADD, "Subtract" to ND_SUB, "Less" to ND_LSS, "LessEqual" to ND_LEQ,
    "Greater" to ND_GTR, "GreaterEqual" to ND_GEQ, "Equal" to ND_EQL, "NotEqual" to ND_NEQ,
    "And" to ND_AND, "Or" to ND_OR
)

// opcodes: FETCH, STORE, PUSH, ADD, SUB, MUL, DIV, MOD, LT, GT, LE, GE, EQ, NE, AND, OR, NEG, NOT, JMP, JZ, PRTC, PRTS, PRTI, HALT
val operators = mapOf(
    ND_LSS to 8, ND_GTR to 9, ND_LEQ to 10, ND_GEQ to 11, ND_EQL to 12, ND_NEQ to 13,
    ND_AND to 14, ND_OR to 15, ND_SUB to 4, ND_ADD to 3, ND_DIV to 6, ND_MUL to 5, ND_MOD to 7
)

val unaryOperators = mapOf(ND_NEGATE to 16, ND_NOT to 17)

val opNames = listOf(
    "fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt", "le", "ge",
    "eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc", "prts", "prti", "halt"
)

class Node(val nodeType: Int, val left: Node? = null, val right: Node? = null, val value: String = "")

val code = ArrayList<Int>()
val stringPool = ArrayList<String>()
val globals = ArrayList<String>()
var inputLines = listOf<String>()
var inputPos = 0

fun error(msg: String): Nothing {
    println(msg)
    exitProcess(1)
}

fun emitByte(x: Int) {
    code.add(x)
}

fun emitWord(x: Int) {
    for (i in 0 until 4) code.add((x ushr (8 * i)) and 0xff)
}

fun emitWordAt(at: Int, n: Int) {
    for (i in 0 until 4) code[at + i] = (n ushr (8 * i)) and 0xff
}

fun bytesToInt(at: Int): Int {
    var v = 0
    for (i in 0 until 4) v = v or (code[at + i] shl (8 * i))
    return v
}

fun hole(): Int {
    val t = code.size
    emitWord(0)
    return t
}

fun fetchVarOffset(name: String): Int {
    var n = globals.indexOf(name)
    if (n < 0) {
        globals.add(name)
        n = globals.size - 1
    }
    return n
}

fun fetchStringOffset(s: String): Int {
    var n = stringPool.indexOf(s)
    if (n < 0) {
        stringPool.add(s)
        n = stringPool.size - 1
    }
    return n
}

fun codeGen(x: Node?) {
    if (x == null) return
    when (x.nodeType) {
        ND_IDENT -> {
            emitByte(FETCH)
            emitWord(fetchVarOffset(x.value))
        }
        ND_INTEGER -> {
            emitByte(PUSH)
            emitWord(x.value.toInt())
        }
        ND_STRING -> {
            emitByte(PUSH)
            emitWord(fetchStringOffset(x.value))
        }
        ND_ASSIGN -> {
            val n = fetchVarOffset(x.left!!.value)
            codeGen(x.right)
            emitByte(STORE)
            emitWord(n)
        }
        ND_IF -> {
            codeGen(x.left)                // expr
            emitByte(JZ)                   // if false, jump
            val p1 = hole()                // make room for jump dest
            codeGen(x.right!!.left)        // if true statements
            var p2 = 0
            if (x.right.right != null) {
                emitByte(JMP)              // jump over else statements
                p2 = hole()
            }
            emitWordAt(p1, code.size - p1)
            if (x.right.right != null) {
                codeGen(x.right.right)     // else statements
                emitWordAt(p2, code.size - p2)
            }
        }
        ND_WHILE -> {
            val p1 = code.size
            codeGen(x.left)
            emitByte(JZ)
            val p2 = hole()
            codeGen(x.right)
            emitByte(JMP)                  // jump back to the top
            emitWord(p1 - code.size)
            emitWordAt(p2, code.size - p2)
        }
        ND_SEQUENCE -> {
            codeGen(x.left)
            codeGen(x.right)
        }
        ND_PRTC -> {
            codeGen(x.left)
            emitByte(PRTC)
        }
        ND_PRTI -> {
            codeGen(x.left)
            emitByte(PRTI)
        }
        ND_PRTS -> {
            codeGen(x.left)
            emitByte(PRTS)
        }
        else -> {
            val op = operators[x.nodeType]
            val uop = unaryOperators[x.nodeType]
            if (op != null) {
                codeGen(x.left)
                codeGen(x.right)
                emitByte(op)
            } else if (uop != null) {
                codeGen(x.left)
                emitByte(uop)
            } else {
                error("error in code generator - found ${x.nodeType}, expecting operator")
            }
        }
    }
}

fun listCode() {
    val out = StringBuilder()
    out.append("Datasize: ${globals.size} Strings: ${stringPool.size}\n")
    for (s in stringPool) out.append(s).append('\n')
    var pc = 0
    while (pc < code.size) {
        out.append(pc.toString().padStart(4)).append(' ')
        val op = code[pc++]
        when {
            op == FETCH || op == STORE -> {
                out.append("${opNames[op]} [${bytesToInt(pc)}]\n")
                pc += 4
            }
            op == PUSH -> {
                out.append("push  ${bytesToInt(pc)}\n")
                pc += 4
            }
            op == JMP -> {
                out.append("jmp    (${bytesToInt(pc)}) ${pc + bytesToInt(pc)}\n")
                pc += 4
            }
            op == JZ -> {
                out.append("jz     (${bytesToInt(pc)}) ${pc + bytesToInt(pc)}\n")
                pc += 4
            }
            op in ADD..HALT -> out.append(opNames[op]).append('\n')
            else -> error("list_code: Unknown opcode $op")
        }
    }
    print(out)
}

fun loadAst(): Node? {
    val line = if (inputPos < inputLines.size) inputLines[inputPos++].trimEnd() else ""
    val sp = line.indexOf(' ')
    val text = if (sp < 0) line else line.substring(0, sp)
    if (text == ";") return null
    val nodeType = allSyms[text] ?: error("Unknown token $text")
    if (sp >= 0) return Node(nodeType, value = line.substring(sp).trimStart())
    val left = loadAst()
    val right = loadAst()
    return Node(nodeType, left, right)
}

fun main(args: Array<String>) {
    val fn = if (args.isNotEmpty()) args[0] else "rsc/input.txt"
    val f = File(fn)
    if (!f.exists()) error("Can't open $fn")
    inputLines = f.readLines()
    val n = loadAst()
    codeGen(n)
    emitByte(HALT)
    listCode()
}
