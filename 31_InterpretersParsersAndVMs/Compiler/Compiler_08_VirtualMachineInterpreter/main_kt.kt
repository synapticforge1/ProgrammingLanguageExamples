// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): a backslash before any character but n or another backslash is kept (the program hung on it).
import java.io.File
import kotlin.system.exitProcess

const val FETCH = 0
const val STORE = 1
const val PUSH = 2
const val ADD = 3
const val SUB = 4
const val MUL = 5
const val DIV = 6
const val MOD = 7
const val LT = 8
const val GT = 9
const val LE = 10
const val GE = 11
const val EQ = 12
const val NE = 13
const val AND = 14
const val OR = 15
const val NEG = 16
const val NOT = 17
const val JMP = 18
const val JZ = 19
const val PRTC = 20
const val PRTS = 21
const val PRTI = 22
const val HALT = 23

val codeMap = mapOf(
    "fetch" to FETCH, "store" to STORE, "push" to PUSH, "add" to ADD, "sub" to SUB, "mul" to MUL,
    "div" to DIV, "mod" to MOD, "lt" to LT, "gt" to GT, "le" to LE, "ge" to GE, "eq" to EQ,
    "ne" to NE, "and" to AND, "or" to OR, "not" to NOT, "neg" to NEG, "jmp" to JMP, "jz" to JZ,
    "prtc" to PRTC, "prts" to PRTS, "prti" to PRTI, "halt" to HALT
)

val code = ArrayList<Int>()
val stringPool = ArrayList<String>()
const val wordSize = 4
val out = StringBuilder()

fun error(msg: String): Nothing {
    println(msg)
    exitProcess(1)
}

fun emitWord(x: Int) {
    for (i in 0 until 4) code.add((x shr (8 * i)) and 0xff)
}

fun bytesToInt(pc: Int): Int =
    code[pc] or (code[pc + 1] shl 8) or (code[pc + 2] shl 16) or (code[pc + 3] shl 24)

fun runVM(dataSize: Int) {
    val stack = ArrayList<Int>()
    repeat(dataSize + 1) { stack.add(0) }
    var pc = 0
    while (true) {
        val op = code[pc]
        pc += 1
        val n = stack.size
        when (op) {
            FETCH -> { stack.add(stack[bytesToInt(pc)]); pc += wordSize }
            STORE -> { stack[bytesToInt(pc)] = stack.removeAt(stack.size - 1); pc += wordSize }
            PUSH -> { stack.add(bytesToInt(pc)); pc += wordSize }
            ADD -> { stack[n - 2] = stack[n - 2] + stack[n - 1]; stack.removeAt(n - 1) }
            SUB -> { stack[n - 2] = stack[n - 2] - stack[n - 1]; stack.removeAt(n - 1) }
            MUL -> { stack[n - 2] = stack[n - 2] * stack[n - 1]; stack.removeAt(n - 1) }
            // use C like division semantics
            DIV -> { stack[n - 2] = stack[n - 2] / stack[n - 1]; stack.removeAt(n - 1) }
            MOD -> { stack[n - 2] = stack[n - 2] % stack[n - 1]; stack.removeAt(n - 1) }
            LT -> { stack[n - 2] = if (stack[n - 2] < stack[n - 1]) 1 else 0; stack.removeAt(n - 1) }
            GT -> { stack[n - 2] = if (stack[n - 2] > stack[n - 1]) 1 else 0; stack.removeAt(n - 1) }
            LE -> { stack[n - 2] = if (stack[n - 2] <= stack[n - 1]) 1 else 0; stack.removeAt(n - 1) }
            GE -> { stack[n - 2] = if (stack[n - 2] >= stack[n - 1]) 1 else 0; stack.removeAt(n - 1) }
            EQ -> { stack[n - 2] = if (stack[n - 2] == stack[n - 1]) 1 else 0; stack.removeAt(n - 1) }
            NE -> { stack[n - 2] = if (stack[n - 2] != stack[n - 1]) 1 else 0; stack.removeAt(n - 1) }
            AND -> { stack[n - 2] = if (stack[n - 2] != 0 && stack[n - 1] != 0) 1 else 0; stack.removeAt(n - 1) }
            OR -> { stack[n - 2] = if (stack[n - 2] != 0 || stack[n - 1] != 0) 1 else 0; stack.removeAt(n - 1) }
            NEG -> stack[n - 1] = -stack[n - 1]
            NOT -> stack[n - 1] = if (stack[n - 1] == 0) 1 else 0
            JMP -> pc += bytesToInt(pc)
            JZ -> {
                if (stack.removeAt(stack.size - 1) != 0) pc += wordSize else pc += bytesToInt(pc)
            }
            PRTC -> out.append(stack.removeAt(stack.size - 1).toChar())
            PRTS -> out.append(stringPool[stack.removeAt(stack.size - 1)])
            PRTI -> out.append(stack.removeAt(stack.size - 1))
            HALT -> return
        }
    }
}

fun strTrans(srce: String): String {
    val dest = StringBuilder()
    var i = 0
    while (i < srce.length) {
        if (srce[i] == '\\' && i + 1 < srce.length) {
            if (srce[i + 1] == 'n') {
                dest.append('\n')
                i += 2
            } else if (srce[i + 1] == '\\') {
                dest.append('\\')
                i += 2
            } else {
                dest.append(srce[i])
                i += 1
            }
        } else {
            dest.append(srce[i])
            i += 1
        }
    }
    return dest.toString()
}

fun loadCode(text: String): Int {
    val lines = text.split("\n")
    var ln = 0
    val first = lines[ln++]
    if (first.isEmpty()) error("empty line")
    val lineList = first.trim().split(Regex("\\s+"))
    val dataSize = lineList[1].toInt()
    val nStrings = lineList[3].toInt()

    for (i in 0 until nStrings) {
        stringPool.add(strTrans(lines[ln++].trim().trim('"')))
    }

    while (ln < lines.size) {
        val parts = lines[ln++].trim().split(Regex("\\s+"))
        if (parts[0].isEmpty()) continue
        val offset = parts[0].toInt()
        val instr = parts[1]
        val opcode = codeMap[instr] ?: error("Unknown instruction $instr at $offset")
        code.add(opcode)
        if (opcode == JMP || opcode == JZ) {
            val p = parts[3].toInt()
            emitWord(p - (offset + 1))
        } else if (opcode == PUSH) {
            emitWord(parts[2].toInt())
        } else if (opcode == FETCH || opcode == STORE) {
            emitWord(parts[2].trim('[', ']').toInt())
        }
    }
    return dataSize
}

fun main(args: Array<String>) {
    val name = if (args.isNotEmpty()) args[0] else "rsc/input.txt"
    val f = File(name)
    if (!f.exists()) error("Can't open $name")
    val dataSize = loadCode(f.readText())
    runVM(dataSize)
    System.out.write(out.toString().toByteArray(Charsets.UTF_8))
    System.out.flush()
}
