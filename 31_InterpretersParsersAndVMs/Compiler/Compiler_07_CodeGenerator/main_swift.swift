// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let FETCH = 0, STORE = 1, PUSH = 2, ADD = 3, SUB = 4, MUL = 5, DIV = 6, MOD = 7, LT = 8, GT = 9,
    LE = 10, GE = 11, EQ = 12, NE = 13, AND = 14, OR = 15, NEG = 16, NOT = 17, JMP = 18, JZ = 19,
    PRTC = 20, PRTS = 21, PRTI = 22, HALT = 23

let allSyms: [String: String] = [
    "Identifier": "Ident", "String": "String", "Integer": "Integer", "Sequence": "Sequence",
    "If": "If", "Prtc": "Prtc", "Prts": "Prts", "Prti": "Prti", "While": "While",
    "Assign": "Assign", "Negate": "Negate", "Not": "Not", "Multiply": "Mul", "Divide": "Div",
    "Mod": "Mod", "Add": "Add", "Subtract": "Sub", "Less": "Lss", "LessEqual": "Leq",
    "Greater": "Gtr", "GreaterEqual": "Geq", "Equal": "Eql", "NotEqual": "Neq", "And": "And",
    "Or": "Or",
]

let operators: [String: Int] = [
    "Lss": LT, "Gtr": GT, "Leq": LE, "Geq": GE, "Eql": EQ, "Neq": NE, "And": AND, "Or": OR,
    "Sub": SUB, "Add": ADD, "Div": DIV, "Mul": MUL, "Mod": MOD,
]

let unaryOperators: [String: Int] = ["Negate": NEG, "Not": NOT]

let opNames = ["fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt", "le", "ge",
    "eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc", "prts", "prti", "halt"]

final class Node {
    var type: String
    var left: Node?
    var right: Node?
    var value: String
    init(_ type: String, left: Node? = nil, right: Node? = nil, value: String = "") {
        self.type = type
        self.left = left
        self.right = right
        self.value = value
    }
}

var code: [Int] = []
var stringPool: [String] = []
var globals: [String] = []
var inputLines: [String] = []
var inputPos = 0

func fail(_ msg: String) -> Never {
    print(msg)
    exit(1)
}

func emitWord(_ x: Int) {
    for i in 0..<4 { code.append((x >> (8 * i)) & 0xff) }
}

func emitWordAt(_ at: Int, _ n: Int) {
    for i in 0..<4 { code[at + i] = (n >> (8 * i)) & 0xff }
}

func bytesToInt(_ at: Int) -> Int {
    var v: UInt32 = 0
    for i in 0..<4 { v |= UInt32(code[at + i]) << UInt32(8 * i) }
    return Int(Int32(bitPattern: v))
}

func hole() -> Int {
    let t = code.count
    emitWord(0)
    return t
}

func fetchVarOffset(_ name: String) -> Int {
    if let n = globals.firstIndex(of: name) { return n }
    globals.append(name)
    return globals.count - 1
}

func fetchStringOffset(_ s: String) -> Int {
    if let n = stringPool.firstIndex(of: s) { return n }
    stringPool.append(s)
    return stringPool.count - 1
}

func codeGen(_ x: Node?) {
    guard let x = x else { return }
    switch x.type {
    case "Ident":
        code.append(FETCH)
        emitWord(fetchVarOffset(x.value))
    case "Integer":
        code.append(PUSH)
        emitWord(Int(x.value)!)
    case "String":
        code.append(PUSH)
        emitWord(fetchStringOffset(x.value))
    case "Assign":
        let n = fetchVarOffset(x.left!.value)
        codeGen(x.right)
        code.append(STORE)
        emitWord(n)
    case "If":
        codeGen(x.left)                    // expr
        code.append(JZ)                    // if false, jump
        let p1 = hole()                    // make room for jump dest
        codeGen(x.right!.left)             // if true statements
        var p2 = 0
        if x.right!.right != nil {
            code.append(JMP)               // jump over else statements
            p2 = hole()
        }
        emitWordAt(p1, code.count - p1)
        if x.right!.right != nil {
            codeGen(x.right!.right)        // else statements
            emitWordAt(p2, code.count - p2)
        }
    case "While":
        let p1 = code.count
        codeGen(x.left)
        code.append(JZ)
        let p2 = hole()
        codeGen(x.right)
        code.append(JMP)                   // jump back to the top
        emitWord(p1 - code.count)
        emitWordAt(p2, code.count - p2)
    case "Sequence":
        codeGen(x.left)
        codeGen(x.right)
    case "Prtc":
        codeGen(x.left)
        code.append(PRTC)
    case "Prti":
        codeGen(x.left)
        code.append(PRTI)
    case "Prts":
        codeGen(x.left)
        code.append(PRTS)
    default:
        if let op = operators[x.type] {
            codeGen(x.left)
            codeGen(x.right)
            code.append(op)
        } else if let uop = unaryOperators[x.type] {
            codeGen(x.left)
            code.append(uop)
        } else {
            fail("error in code generator - found \(x.type), expecting operator")
        }
    }
}

func listCode() {
    var out = "Datasize: \(globals.count) Strings: \(stringPool.count)\n"
    for s in stringPool { out += s + "\n" }
    var pc = 0
    while pc < code.count {
        let addr = String(pc)
        out += String(repeating: " ", count: max(0, 4 - addr.count)) + addr + " "
        let op = code[pc]
        pc += 1
        if op == FETCH || op == STORE {
            out += "\(opNames[op]) [\(bytesToInt(pc))]\n"
            pc += 4
        } else if op == PUSH {
            out += "push  \(bytesToInt(pc))\n"
            pc += 4
        } else if op == JMP {
            out += "jmp    (\(bytesToInt(pc))) \(pc + bytesToInt(pc))\n"
            pc += 4
        } else if op == JZ {
            out += "jz     (\(bytesToInt(pc))) \(pc + bytesToInt(pc))\n"
            pc += 4
        } else if op >= ADD && op <= HALT {
            out += opNames[op] + "\n"
        } else {
            fail("list_code: Unknown opcode \(op)")
        }
    }
    print(out, terminator: "")
}

func loadAst() -> Node? {
    var line = ""
    if inputPos < inputLines.count {
        line = inputLines[inputPos]
        inputPos += 1
    }
    while let last = line.last, last == " " || last == "\t" || last == "\r" { line.removeLast() }
    let sp = line.firstIndex(of: " ")
    let text = sp == nil ? line : String(line[line.startIndex..<sp!])
    if text == ";" { return nil }
    guard let type = allSyms[text] else { fail("Unknown token \(text)") }
    if let sp = sp {
        let rest = line[sp...].drop(while: { $0 == " " })
        return Node(type, value: String(rest))
    }
    let left = loadAst()
    let right = loadAst()
    return Node(type, left: left, right: right)
}

let fileName = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "rsc/input.txt"
guard let text = try? String(contentsOfFile: fileName, encoding: .utf8) else {
    fail("Can't open \(fileName)")
}
inputLines = text.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
let tree = loadAst()
codeGen(tree)
code.append(HALT)
listCode()
