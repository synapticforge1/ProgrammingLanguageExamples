import * as fs from 'fs';
import * as readline from 'readline';

enum NodeType {
    Ident, String, Integer, Sequence, If, Prtc, Prts, Prti, While,
    Assign, Negate, Not, Mul, Div, Mod, Add, Sub, Lss, Leq,
    Gtr, Geq, Eql, Neq, And, Or
}

enum OpCode {
    FETCH, STORE, PUSH, ADD, SUB, MUL, DIV, MOD, LT, GT, LE, GE, EQ, NE, AND, OR, NEG, NOT,
    JMP, JZ, PRTC, PRTS, PRTI, HALT
}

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

let inputFile: readline.Interface | null = null;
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
    constructor(
        public nodeType: NodeType,
        public left: Node | null = null,
        public right: Node | null = null,
        public value: string | number | null = null
    ) {}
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
    const line = await new Promise<string>((resolve) => {
        if (inputFile) {
            inputFile.question('', resolve);
        } else {
            resolve('');
        }
    });

    const lineList = line.split(/\s+/).filter(Boolean);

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
    if (process.argv.length > 2) {
        try {
            const fileStream = fs.createReadStream(process.argv[2]);
            inputFile = readline.createInterface({
                input: fileStream,
                crlfDelay: Infinity
            });
        } catch (e) {
            error(`Can't open ${process.argv[2]}`);
        }
    } else {
        inputFile = readline.createInterface({
            input: process.stdin,
            output: process.stdout
        });
    }

    const n = await loadAst();
    codeGen(n);
    codeFinish();
    listCode();

    if (inputFile) {
        inputFile.close();
    }
}

main();

