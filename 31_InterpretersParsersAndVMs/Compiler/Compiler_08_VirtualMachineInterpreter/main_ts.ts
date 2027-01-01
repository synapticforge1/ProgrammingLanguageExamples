// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D59): reads rsc/input.txt when no file is given. Also: loadCode reads the whole file (readline question() returned nothing on a file, so it printed "empty line") and splits on any whitespace.
// Changed (D92): a constant object replaces the enum, because Node only strips types.
import * as fs from 'fs';

const Opcode = {
    FETCH: 0, STORE: 1, PUSH: 2, ADD: 3, SUB: 4, MUL: 5, DIV: 6, MOD: 7, LT: 8, GT: 9, LE: 10, GE: 11, EQ: 12, NE: 13, AND: 14, OR: 15, NEG: 16, NOT: 17,
    JMP: 18, JZ: 19, PRTC: 20, PRTS: 21, PRTI: 22, HALT: 23,
} as const;
type Opcode = (typeof Opcode)[keyof typeof Opcode];

const codeMap: { [key: string]: Opcode } = {
    "fetch": Opcode.FETCH,
    "store": Opcode.STORE,
    "push":  Opcode.PUSH,
    "add":   Opcode.ADD,
    "sub":   Opcode.SUB,
    "mul":   Opcode.MUL,
    "div":   Opcode.DIV,
    "mod":   Opcode.MOD,
    "lt":    Opcode.LT,
    "gt":    Opcode.GT,
    "le":    Opcode.LE,
    "ge":    Opcode.GE,
    "eq":    Opcode.EQ,
    "ne":    Opcode.NE,
    "and":   Opcode.AND,
    "or":    Opcode.OR,
    "not":   Opcode.NOT,
    "neg":   Opcode.NEG,
    "jmp":   Opcode.JMP,
    "jz":    Opcode.JZ,
    "prtc":  Opcode.PRTC,
    "prts":  Opcode.PRTS,
    "prti":  Opcode.PRTI,
    "halt":  Opcode.HALT
};

let inputText = "";
let code: number[] = [];
let stringPool: string[] = [];
const wordSize = 4;

function error(msg: string): never {
    console.error(msg);
    process.exit(1);
}

function intToBytes(val: number): Buffer {
    const buf = Buffer.alloc(4);
    buf.writeInt32LE(val);
    return buf;
}

function bytesToInt(buf: Buffer): number {
    return buf.readInt32LE();
}

function emitByte(x: number): void {
    code.push(x);
}

function emitWord(x: number): void {
    const buf = intToBytes(x);
    for (let i = 0; i < buf.length; i++) {
        code.push(buf[i]);
    }
}

function runVM(dataSize: number): void {
    const stack: number[] = new Array(dataSize + 1).fill(0);
    let pc = 0;

    while (true) {
        const op = code[pc];
        pc++;

        switch (op) {
            case Opcode.FETCH:
                stack.push(stack[bytesToInt(Buffer.from(code.slice(pc, pc + wordSize)))]);
                pc += wordSize;
                break;
            case Opcode.STORE:
                stack[bytesToInt(Buffer.from(code.slice(pc, pc + wordSize)))] = stack.pop()!;
                pc += wordSize;
                break;
            case Opcode.PUSH:
                stack.push(bytesToInt(Buffer.from(code.slice(pc, pc + wordSize))));
                pc += wordSize;
                break;
            case Opcode.ADD:   stack[stack.length - 2] += stack.pop()!; break;
            case Opcode.SUB:   stack[stack.length - 2] -= stack.pop()!; break;
            case Opcode.MUL:   stack[stack.length - 2] *= stack.pop()!; break;
            case Opcode.DIV:   stack[stack.length - 2] = Math.trunc(stack[stack.length - 2] / stack.pop()!); break;
            case Opcode.MOD:   stack[stack.length - 2] = Math.trunc(stack[stack.length - 2] % stack.pop()!); break;
            case Opcode.LT:    stack[stack.length - 2] = +(stack[stack.length - 2] < stack.pop()!); break;
            case Opcode.GT:    stack[stack.length - 2] = +(stack[stack.length - 2] > stack.pop()!); break;
            case Opcode.LE:    stack[stack.length - 2] = +(stack[stack.length - 2] <= stack.pop()!); break;
            case Opcode.GE:    stack[stack.length - 2] = +(stack[stack.length - 2] >= stack.pop()!); break;
            case Opcode.EQ:    stack[stack.length - 2] = +(stack[stack.length - 2] === stack.pop()!); break;
            case Opcode.NE:    stack[stack.length - 2] = +(stack[stack.length - 2] !== stack.pop()!); break;
            case Opcode.AND:   stack[stack.length - 2] = +(stack[stack.length - 2] && stack.pop()!); break;
            case Opcode.OR:    stack[stack.length - 2] = +(stack[stack.length - 2] || stack.pop()!); break;
            case Opcode.NEG:   stack[stack.length - 1] = -stack[stack.length - 1]; break;
            case Opcode.NOT:   stack[stack.length - 1] = +!stack[stack.length - 1]; break;
            case Opcode.JMP:   pc += bytesToInt(Buffer.from(code.slice(pc, pc + wordSize))); break;
            case Opcode.JZ:
                if (stack.pop()) {
                    pc += wordSize;
                } else {
                    pc += bytesToInt(Buffer.from(code.slice(pc, pc + wordSize)));
                }
                break;
            case Opcode.PRTC:  process.stdout.write(String.fromCharCode(stack.pop()!)); break;
            case Opcode.PRTS:  process.stdout.write(stringPool[stack.pop()!]); break;
            case Opcode.PRTI:  process.stdout.write(stack.pop()!.toString()); break;
            case Opcode.HALT:  return;
        }
    }
}

function strTrans(srce: string): string {
    let dest = "";
    for (let i = 0; i < srce.length; i++) {
        if (srce[i] === '\\' && i + 1 < srce.length) {
            if (srce[i + 1] === 'n') {
                dest += '\n';
                i++;
            } else if (srce[i + 1] === '\\') {
                dest += '\\';
                i++;
            }
        } else {
            dest += srce[i];
        }
    }
    return dest;
}

function loadCode(): number {
    const lines = inputText.split('\n');
    let ln = 0;

    const firstLine = lines[ln++];
    if (!firstLine) {
        error("empty line");
    }

    const [, dataSize, , nStrings] = firstLine.trim().split(/\s+/).map(Number);

    for (let i = 0; i < nStrings; i++) {
        const line = lines[ln++];
        stringPool.push(strTrans(line.trim().slice(1, -1)));
    }

    for (; ln < lines.length; ln++) {
        const line = lines[ln];
        if (line.trim() === '') continue;
        const [offset, instr, ...rest] = line.trim().split(/\s+/);
        const opcode = codeMap[instr];
        if (opcode === undefined) {
            error(`Unknown instruction ${instr} at ${offset}`);
        }
        emitByte(opcode);
        if (opcode === Opcode.JMP || opcode === Opcode.JZ) {
            const p = parseInt(rest[1]);
            emitWord(p - (parseInt(offset) + 1));
        } else if (opcode === Opcode.PUSH) {
            emitWord(parseInt(rest[0]));
        } else if (opcode === Opcode.FETCH || opcode === Opcode.STORE) {
            emitWord(parseInt(rest[0].replace(/[\[\]]/g, '')));
        }
    }

    return dataSize;
}

function main() {
    const name = process.argv.length > 2 ? process.argv[2] : "rsc/input.txt";
    try {
        inputText = fs.readFileSync(name, 'utf8');
    } catch (e) {
        error(`Can't open ${name}`);
    }

    const dataSize = loadCode();
    runVM(dataSize);
}

main();
