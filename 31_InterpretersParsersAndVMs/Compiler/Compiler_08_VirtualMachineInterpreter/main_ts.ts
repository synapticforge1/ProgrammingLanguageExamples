import * as fs from 'fs';
import * as readline from 'readline';

enum Opcode {
    FETCH, STORE, PUSH, ADD, SUB, MUL, DIV, MOD, LT, GT, LE, GE, EQ, NE, AND, OR, NEG, NOT,
    JMP, JZ, PRTC, PRTS, PRTI, HALT
}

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

let inputFile: fs.ReadStream | null = null;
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

async function loadCode(): Promise<number> {
    const rl = readline.createInterface({
        input: inputFile || process.stdin,
        crlfDelay: Infinity
    });

    const firstLine = await rl.question('');
    if (!firstLine) {
        error("empty line");
    }

    const [, dataSize, , nStrings] = firstLine.split(' ').map(Number);

    for (let i = 0; i < nStrings; i++) {
        const line = await rl.question('');
        stringPool.push(strTrans(line.trim().slice(1, -1)));
    }

    for await (const line of rl) {
        if (line.trim() === '') continue;
        const [offset, instr, ...rest] = line.split(' ');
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

async function main() {
    if (process.argv.length > 2) {
        try {
            inputFile = fs.createReadStream(process.argv[2]);
        } catch (e) {
            error(`Can't open ${process.argv[2]}`);
        }
    }

    const dataSize = await loadCode();
    runVM(dataSize);
}

main().catch(console.error);

