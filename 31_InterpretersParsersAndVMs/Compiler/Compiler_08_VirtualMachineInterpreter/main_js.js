// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_py.py (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const fs = require('fs');

const [FETCH, STORE, PUSH, ADD, SUB, MUL, DIV, MOD, LT, GT, LE, GE, EQ, NE, AND, OR, NEG, NOT,
    JMP, JZ, PRTC, PRTS, PRTI, HALT] = Array.from({ length: 24 }, (_, i) => i);

const codeMap = {
    fetch: FETCH, store: STORE, push: PUSH, add: ADD, sub: SUB, mul: MUL, div: DIV, mod: MOD,
    lt: LT, gt: GT, le: LE, ge: GE, eq: EQ, ne: NE, and: AND, or: OR, not: NOT, neg: NEG,
    jmp: JMP, jz: JZ, prtc: PRTC, prts: PRTS, prti: PRTI, halt: HALT,
};

const code = [];
const stringPool = [];
const wordSize = 4;
let out = "";

function error(msg) {
    console.log(msg);
    process.exit(1);
}

function emitByte(x) {
    code.push(x);
}

function emitWord(x) {
    for (let i = 0; i < 4; i++) {
        code.push((x >> (8 * i)) & 0xff);
    }
}

function bytesToInt(pc) {
    return code[pc] | (code[pc + 1] << 8) | (code[pc + 2] << 16) | (code[pc + 3] << 24);
}

function runVM(dataSize) {
    const stack = new Array(dataSize + 1).fill(0);
    let pc = 0;
    while (true) {
        const op = code[pc];
        pc += 1;
        const n = stack.length;
        switch (op) {
            case FETCH: stack.push(stack[bytesToInt(pc)]); pc += wordSize; break;
            case STORE: stack[bytesToInt(pc)] = stack.pop(); pc += wordSize; break;
            case PUSH: stack.push(bytesToInt(pc)); pc += wordSize; break;
            case ADD: stack[n - 2] = (stack[n - 2] + stack[n - 1]) | 0; stack.pop(); break;
            case SUB: stack[n - 2] = (stack[n - 2] - stack[n - 1]) | 0; stack.pop(); break;
            case MUL: stack[n - 2] = Math.imul(stack[n - 2], stack[n - 1]); stack.pop(); break;
            // use C like division semantics
            case DIV: stack[n - 2] = Math.trunc(stack[n - 2] / stack[n - 1]); stack.pop(); break;
            case MOD: stack[n - 2] = Math.trunc(stack[n - 2] % stack[n - 1]); stack.pop(); break;
            case LT: stack[n - 2] = +(stack[n - 2] < stack[n - 1]); stack.pop(); break;
            case GT: stack[n - 2] = +(stack[n - 2] > stack[n - 1]); stack.pop(); break;
            case LE: stack[n - 2] = +(stack[n - 2] <= stack[n - 1]); stack.pop(); break;
            case GE: stack[n - 2] = +(stack[n - 2] >= stack[n - 1]); stack.pop(); break;
            case EQ: stack[n - 2] = +(stack[n - 2] === stack[n - 1]); stack.pop(); break;
            case NE: stack[n - 2] = +(stack[n - 2] !== stack[n - 1]); stack.pop(); break;
            case AND: stack[n - 2] = +(stack[n - 2] !== 0 && stack[n - 1] !== 0); stack.pop(); break;
            case OR: stack[n - 2] = +(stack[n - 2] !== 0 || stack[n - 1] !== 0); stack.pop(); break;
            case NEG: stack[n - 1] = -stack[n - 1]; break;
            case NOT: stack[n - 1] = +(stack[n - 1] === 0); break;
            case JMP: pc += bytesToInt(pc); break;
            case JZ:
                if (stack.pop()) {
                    pc += wordSize;
                } else {
                    pc += bytesToInt(pc);
                }
                break;
            case PRTC: out += String.fromCharCode(stack.pop()); break;
            case PRTS: out += stringPool[stack.pop()]; break;
            case PRTI: out += String(stack.pop()); break;
            case HALT: return;
        }
    }
}

function strTrans(srce) {
    let dest = "";
    let i = 0;
    while (i < srce.length) {
        if (srce[i] === '\\' && i + 1 < srce.length) {
            if (srce[i + 1] === 'n') {
                dest += '\n';
                i += 2;
            } else if (srce[i + 1] === '\\') {
                dest += '\\';
                i += 2;
            }
        } else {
            dest += srce[i];
            i += 1;
        }
    }
    return dest;
}

function loadCode(text) {
    const lines = text.split('\n');
    let ln = 0;
    const first = lines[ln++];
    if (first === undefined || first.length === 0) {
        error("empty line");
    }
    const lineList = first.trim().split(/\s+/);
    const dataSize = parseInt(lineList[1]);
    const nStrings = parseInt(lineList[3]);

    for (let i = 0; i < nStrings; i++) {
        stringPool.push(strTrans(lines[ln++].replace(/^["\n]+|["\n]+$/g, '')));
    }

    for (; ln < lines.length; ln++) {
        const parts = lines[ln].trim().split(/\s+/);
        if (parts[0] === '') continue;
        const offset = parseInt(parts[0]);
        const instr = parts[1];
        const opcode = codeMap[instr];
        if (opcode === undefined) {
            error(`Unknown instruction ${instr} at ${offset}`);
        }
        emitByte(opcode);
        if (opcode === JMP || opcode === JZ) {
            const p = parseInt(parts[3]);
            emitWord(p - (offset + 1));
        } else if (opcode === PUSH) {
            emitWord(parseInt(parts[2]));
        } else if (opcode === FETCH || opcode === STORE) {
            emitWord(parseInt(parts[2].replace(/^\[|\]$/g, '')));
        }
    }
    return dataSize;
}

const name = process.argv.length > 2 ? process.argv[2] : "input.txt";
let text;
try {
    text = fs.readFileSync(name, 'utf8');
} catch (e) {
    error(`Can't open ${name}`);
}
const dataSize = loadCode(text);
runVM(dataSize);
process.stdout.write(out);
