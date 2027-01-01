// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): a backslash before any character but n or another backslash is kept (the program hung on it).
import Foundation

let FETCH = 0, STORE = 1, PUSH = 2, ADD = 3, SUB = 4, MUL = 5, DIV = 6, MOD = 7, LT = 8, GT = 9
let LE = 10, GE = 11, EQ = 12, NE = 13, AND = 14, OR = 15, NEG = 16, NOT = 17, JMP = 18, JZ = 19
let PRTC = 20, PRTS = 21, PRTI = 22, HALT = 23

let codeMap: [String: Int] = [
    "fetch": FETCH, "store": STORE, "push": PUSH, "add": ADD, "sub": SUB, "mul": MUL, "div": DIV,
    "mod": MOD, "lt": LT, "gt": GT, "le": LE, "ge": GE, "eq": EQ, "ne": NE, "and": AND, "or": OR,
    "not": NOT, "neg": NEG, "jmp": JMP, "jz": JZ, "prtc": PRTC, "prts": PRTS, "prti": PRTI, "halt": HALT,
]

var code: [UInt8] = []
var stringPool: [String] = []
let wordSize = 4
var out = ""

func fail(_ msg: String) -> Never {
    print(msg)
    exit(1)
}

func emitWord(_ x: Int32) {
    let u = UInt32(bitPattern: x)
    for i in 0..<4 {
        code.append(UInt8((u >> UInt32(8 * i)) & 0xff))
    }
}

func bytesToInt(_ pc: Int) -> Int {
    let v = UInt32(code[pc]) | (UInt32(code[pc + 1]) << 8) | (UInt32(code[pc + 2]) << 16) | (UInt32(code[pc + 3]) << 24)
    return Int(Int32(bitPattern: v))
}

func runVM(_ dataSize: Int) {
    var stack = [Int](repeating: 0, count: dataSize + 1)
    var pc = 0
    while true {
        let op = Int(code[pc])
        pc += 1
        let n = stack.count
        switch op {
        case FETCH: stack.append(stack[bytesToInt(pc)]); pc += wordSize
        case STORE: stack[bytesToInt(pc)] = stack.removeLast(); pc += wordSize
        case PUSH: stack.append(bytesToInt(pc)); pc += wordSize
        case ADD: stack[n - 2] = stack[n - 2] + stack[n - 1]; stack.removeLast()
        case SUB: stack[n - 2] = stack[n - 2] - stack[n - 1]; stack.removeLast()
        case MUL: stack[n - 2] = stack[n - 2] * stack[n - 1]; stack.removeLast()
        // use C like division semantics
        case DIV: stack[n - 2] = stack[n - 2] / stack[n - 1]; stack.removeLast()
        case MOD: stack[n - 2] = stack[n - 2] % stack[n - 1]; stack.removeLast()
        case LT: stack[n - 2] = stack[n - 2] < stack[n - 1] ? 1 : 0; stack.removeLast()
        case GT: stack[n - 2] = stack[n - 2] > stack[n - 1] ? 1 : 0; stack.removeLast()
        case LE: stack[n - 2] = stack[n - 2] <= stack[n - 1] ? 1 : 0; stack.removeLast()
        case GE: stack[n - 2] = stack[n - 2] >= stack[n - 1] ? 1 : 0; stack.removeLast()
        case EQ: stack[n - 2] = stack[n - 2] == stack[n - 1] ? 1 : 0; stack.removeLast()
        case NE: stack[n - 2] = stack[n - 2] != stack[n - 1] ? 1 : 0; stack.removeLast()
        case AND: stack[n - 2] = (stack[n - 2] != 0 && stack[n - 1] != 0) ? 1 : 0; stack.removeLast()
        case OR: stack[n - 2] = (stack[n - 2] != 0 || stack[n - 1] != 0) ? 1 : 0; stack.removeLast()
        case NEG: stack[n - 1] = -stack[n - 1]
        case NOT: stack[n - 1] = stack[n - 1] == 0 ? 1 : 0
        case JMP: pc += bytesToInt(pc)
        case JZ:
            if stack.removeLast() != 0 {
                pc += wordSize
            } else {
                pc += bytesToInt(pc)
            }
        case PRTC: out.unicodeScalars.append(Unicode.Scalar(UInt8(stack.removeLast())))
        case PRTS: out += stringPool[stack.removeLast()]
        case PRTI: out += String(stack.removeLast())
        case HALT: return
        default: break
        }
    }
}

func strTrans(_ srce: String) -> String {
    let s = Array(srce)
    var dest = ""
    var i = 0
    while i < s.count {
        if s[i] == "\\" && i + 1 < s.count {
            if s[i + 1] == "n" {
                dest.append("\n")
                i += 2
            } else if s[i + 1] == "\\" {
                dest.append("\\")
                i += 2
            } else {
                dest.append(s[i])
                i += 1
            }
        } else {
            dest.append(s[i])
            i += 1
        }
    }
    return dest
}

func loadCode(_ text: String) -> Int {
    let lines = text.components(separatedBy: "\n")
    var ln = 0
    let first = lines[ln]
    ln += 1
    if first.isEmpty { fail("empty line") }
    let lineList = first.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\r" }).map(String.init)
    let dataSize = Int(lineList[1])!
    let nStrings = Int(lineList[3])!

    for _ in 0..<nStrings {
        let l = lines[ln].trimmingCharacters(in: .whitespaces).trimmingCharacters(in: CharacterSet(charactersIn: "\""))
        stringPool.append(strTrans(l))
        ln += 1
    }

    while ln < lines.count {
        let parts = lines[ln].split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\r" }).map(String.init)
        ln += 1
        if parts.isEmpty { continue }
        let offset = Int(parts[0])!
        let instr = parts[1]
        guard let opcode = codeMap[instr] else { fail("Unknown instruction \(instr) at \(offset)") }
        code.append(UInt8(opcode))
        if opcode == JMP || opcode == JZ {
            let p = Int(parts[3])!
            emitWord(Int32(p - (offset + 1)))
        } else if opcode == PUSH {
            emitWord(Int32(parts[2])!)
        } else if opcode == FETCH || opcode == STORE {
            emitWord(Int32(parts[2].trimmingCharacters(in: CharacterSet(charactersIn: "[]")))!)
        }
    }
    return dataSize
}

let name = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "rsc/input.txt"
guard let text = try? String(contentsOfFile: name, encoding: .utf8) else { fail("Can't open \(name)") }
let dataSize = loadCode(text)
runVM(dataSize)
FileHandle.standardOutput.write(out.data(using: .utf8)!)
