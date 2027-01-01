// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D59): reads rsc/input.txt when no file is given (the file is read whole, since the readline version produced no output from a file).
// Changed: a leaf value keeps its spaces ("count is: " was cut at the first space), so the string pool matches the other languages.
// Changed (D92): a constant object replaces the enum, because Node only strips types.
import * as fs from 'fs';

const NodeType = {
    Ident: 0, String: 1, Integer: 2, Sequence: 3, If: 4, Prtc: 5, Prts: 6, Prti: 7, While: 8,
    Assign: 9, Negate: 10, Not: 11, Mul: 12, Div: 13, Mod: 14, Add: 15, Sub: 16, Lss: 17, Leq: 18,
    Gtr: 19, Geq: 20, Eql: 21, Neq: 22, And: 23, Or: 24,
} as const;
type NodeType = (typeof NodeType)[keyof typeof NodeType];

const OpCode = {
    FETCH: 0, STORE: 1, PUSH: 2, ADD: 3, SUB: 4, MUL: 5, DIV: 6, MOD: 7, LT: 8, GT: 9, LE: 10, GE: 11, EQ: 12, NE: 13, AND: 14, OR: 15, NEG: 16, NOT: 17,
    JMP: 18, JZ: 19, PRTC: 20, PRTS: 21, PRTI: 22, HALT: 23,
} as const;
type OpCode = (typeof OpCode)[keyof typeof OpCode];

const allSyms: { [key: string]: NodeType } = {
    "Identifier": NodeType.Ident, "String": NodeType.String,
    "Integer": NodeType.Integer, "Sequence": NodeType.Sequence,
    "If": NodeType.If, "Prtc": NodeType.Prtc,
    "Prts": NodeType.Prts, "Prti": NodeType.Prti,
    "While": NodeType.While, "Assign": NodeType.Assign,
    "Negate": NodeType.Negate, "Not": NodeType.Not,
    "Multiply": NodeType.Mul, "Divide": NodeType.Div,
    "Mod": NodeType.Mod, "Add": NodeType.Add,
    "Subtract": NodeType.Sub, "Less": NodeType.Lss,
    "LessEqual": NodeType.Leq, "Greater": NodeType.Gtr,
    "GreaterEqual": NodeType.Geq, "Equal": NodeType.Eql,
    "NotEqual": NodeType.Neq, "And": NodeType.And,
    "Or": NodeType.Or
};

const operators: { [key in NodeType]?: OpCode } = {
    [NodeType.Lss]: OpCode.LT, [NodeType.Gtr]: OpCode.GT, [NodeType.Leq]: OpCode.LE,
    [NodeType.Geq]: OpCode.GE, [NodeType.Eql]: OpCode.EQ, [NodeType.Neq]: OpCode.NE,
    [NodeType.And]: OpCode.AND, [NodeType.Or]: OpCode.OR, [NodeType.Sub]: OpCode.SUB,
    [NodeType.Add]: OpCode.ADD, [NodeType.Div]: OpCode.DIV, [NodeType.Mul]: OpCode.MUL,
    [NodeType.Mod]: OpCode.MOD
};

const unaryOperators: { [key in NodeType]?: OpCode } = {
    [NodeType.Negate]: OpCode.NEG, [NodeType.Not]: OpCode.NOT
};

let inputLines: string[] = [];
let inputPos = 0;
let code: number[] = [];
let stringPool: { [key: string]: number } = {};
let globals: { [key: string]: number } = {};
let stringN: number = 0;
let globalsN: number = 0;
const wordSize: number = 4;

function error(msg: string): never {
    console.error(msg);
    process.exit(1);
}

function intToBytes(val: number): number[] {
    const buffer = Buffer.alloc(4);
    buffer.writeInt32LE(val);
    return Array.from(buffer);
}

function bytesToInt(bstr: number[]): number {
    const buffer = Buffer.from(bstr);
    return buffer.readInt32LE();
}

class Node {
    nodeType: NodeType;
    left: Node | null;
    right: Node | null;
    value: string | number | null;

    constructor(
        nodeType: NodeType,
        left: Node | null = null,
        right: Node | null = null,
        value: string | number | null = null,
    ) {
        this.nodeType = nodeType;
        this.left = left;
        this.right = right;
        this.value = value;
    }
}

function makeNode(oper: NodeType, left: Node, right: Node | null = null): Node {
    return new Node(oper, left, right);
}

function makeLeaf(oper: NodeType, n: string | number): Node {
    return new Node(oper, null, null, n);
}

function emitByte(x: number): void {
    code.push(x);
}

function emitWord(x: number): void {
    const s = intToBytes(x);
    code.push(...s);
}

function emitWordAt(at: number, n: number): void {
    const s = intToBytes(n);
    for (let i = 0; i < wordSize; i++) {
        code[at + i] = s[i];
    }
}

function hole(): number {
    const t = code.length;
    emitWord(0);
    return t;
}

function fetchVarOffset(name: string): number {
    let n = globals[name];
    if (n === undefined) {
        globals[name] = globalsN;
        n = globalsN;
        globalsN++;
    }
    return n;
}

function fetchStringOffset(theString: string): number {
    let n = stringPool[theString];
    if (n === undefined) {
        stringPool[theString] = stringN;
        n = stringN;
        stringN++;
    }
    return n;
}

function codeGen(x: Node | null): void {
    if (x === null) return;
    switch (x.nodeType) {
        case NodeType.Ident:
            emitByte(OpCode.FETCH);
            const n = fetchVarOffset(x.value as string);
            emitWord(n);
            break;
        case NodeType.Integer:
            emitByte(OpCode.PUSH);
            emitWord(x.value as number);
            break;
        case NodeType.String:
            emitByte(OpCode.PUSH);
            const strOffset = fetchStringOffset(x.value as string);
            emitWord(strOffset);
            break;
        case NodeType.Assign:
            const varOffset = fetchVarOffset((x.left as Node).value as string);
            codeGen(x.right);
            emitByte(OpCode.STORE);
            emitWord(varOffset);
            break;
        case NodeType.If:
            codeGen(x.left);
            emitByte(OpCode.JZ);
            const p1 = hole();
            codeGen((x.right as Node).left);
            if ((x.right as Node).right !== null) {
                emitByte(OpCode.JMP);
                const p2 = hole();
                emitWordAt(p1, code.length - p1);
                codeGen((x.right as Node).right);
                emitWordAt(p2, code.length - p2);
            } else {
                emitWordAt(p1, code.length - p1);
            }
            break;
        case NodeType.While:
            const p1While = code.length;
            codeGen(x.left);
            emitByte(OpCode.JZ);
            const p2While = hole();
            codeGen(x.right);
            emitByte(OpCode.JMP);
            emitWord(p1While - code.length);
            emitWordAt(p2While, code.length - p2While);
            break;
        case NodeType.Sequence:
            codeGen(x.left);
            codeGen(x.right);
            break;
        case NodeType.Prtc:
            codeGen(x.left);
            emitByte(OpCode.PRTC);
            break;
        case NodeType.Prti:
            codeGen(x.left);
            emitByte(OpCode.PRTI);
            break;
        case NodeType.Prts:
            codeGen(x.left);
            emitByte(OpCode.PRTS);
            break;
        default:
            if (operators[x.nodeType] !== undefined) {
                codeGen(x.left);
                codeGen(x.right);
                emitByte(operators[x.nodeType] as OpCode);
            } else if (unaryOperators[x.nodeType] !== undefined) {
                codeGen(x.left);
                emitByte(unaryOperators[x.nodeType] as OpCode);
            } else {
                error(`Error in code generator - found ${x.nodeType}, expecting operator`);
            }
    }
}

function codeFinish(): void {
    emitByte(OpCode.HALT);
}

function listCode(): void {
    console.log(`Datasize: ${Object.keys(globals).length} Strings: ${Object.keys(stringPool).length}`);

    Object.keys(stringPool).sort((a, b) => stringPool[a] - stringPool[b]).forEach(k => {
        console.log(k);
    });

    let pc = 0;
    while (pc < code.length) {
        process.stdout.write(`${pc.toString().padStart(4)} `);
        const op = code[pc];
        pc++;
        switch (op) {
            case OpCode.FETCH:
                const fetchX = bytesToInt(code.slice(pc, pc + wordSize));
                console.log(`fetch [${fetchX}]`);
                pc += wordSize;
                break;
            case OpCode.STORE:
                const storeX = bytesToInt(code.slice(pc, pc + wordSize));
                console.log(`store [${storeX}]`);
                pc += wordSize;
                break;
            case OpCode.PUSH:
                const pushX = bytesToInt(code.slice(pc, pc + wordSize));
                console.log(`push  ${pushX}`);
                pc += wordSize;
                break;
            case OpCode.ADD: console.log("add"); break;
            case OpCode.SUB: console.log("sub"); break;
            case OpCode.MUL: console.log("mul"); break;
            case OpCode.DIV: console.log("div"); break;
            case OpCode.MOD: console.log("mod"); break;
            case OpCode.LT: console.log("lt"); break;
            case OpCode.GT: console.log("gt"); break;
            case OpCode.LE: console.log("le"); break;
            case OpCode.GE: console.log("ge"); break;
            case OpCode.EQ: console.log("eq"); break;
            case OpCode.NE: console.log("ne"); break;
            case OpCode.AND: console.log("and"); break;
            case OpCode.OR: console.log("or"); break;
            case OpCode.NEG: console.log("neg"); break;
            case OpCode.NOT: console.log("not"); break;
            case OpCode.JMP:
                const jmpX = bytesToInt(code.slice(pc, pc + wordSize));
                console.log(`jmp    (${jmpX}) ${pc + jmpX}`);
                pc += wordSize;
                break;
            case OpCode.JZ:
                const jzX = bytesToInt(code.slice(pc, pc + wordSize));
                console.log(`jz     (${jzX}) ${pc + jzX}`);
                pc += wordSize;
                break;
            case OpCode.PRTC: console.log("prtc"); break;
            case OpCode.PRTI: console.log("prti"); break;
            case OpCode.PRTS: console.log("prts"); break;
            case OpCode.HALT: console.log("halt"); break;
            default: error(`list_code: Unknown opcode ${op}`);
        }
    }
}

async function loadAst(): Promise<Node | null> {
    const line = inputPos < inputLines.length ? inputLines[inputPos++] : '';

    const trimmed = line.trim();
    const sp = trimmed.search(/\s/);
    const lineList = trimmed === "" ? [] : (sp < 0 ? [trimmed] : [trimmed.slice(0, sp), trimmed.slice(sp).trim()]);

    if (lineList.length === 0) return null;

    const text = lineList[0];
    if (text === ";") {
        return null;
    }
    const nodeType = allSyms[text];

    if (lineList.length > 1) {
        const value = lineList[1];
        if (/^\d+$/.test(value)) {
            return makeLeaf(nodeType, parseInt(value));
        }
        return makeLeaf(nodeType, value);
    }

    const left = await loadAst();
    const right = await loadAst();
    return makeNode(nodeType, left as Node, right);
}

async function main() {
    const fileName = process.argv.length > 2 ? process.argv[2] : "rsc/input.txt";
    try {
        inputLines = fs.readFileSync(fileName, 'utf8').split(/\r?\n/);
    } catch (e) {
        error(`Can't open ${fileName}`);
    }

    const n = await loadAst();
    codeGen(n);
    codeFinish();
    listCode();
}

main();

