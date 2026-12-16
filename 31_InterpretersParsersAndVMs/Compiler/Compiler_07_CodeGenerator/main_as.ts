// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. Reads argv[1] or input.txt through WASI. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

const ND_IDENT: i32 = 0;
const ND_STRING: i32 = 1;
const ND_INTEGER: i32 = 2;
const ND_SEQUENCE: i32 = 3;
const ND_IF: i32 = 4;
const ND_PRTC: i32 = 5;
const ND_PRTS: i32 = 6;
const ND_PRTI: i32 = 7;
const ND_WHILE: i32 = 8;
const ND_ASSIGN: i32 = 9;
const ND_NEGATE: i32 = 10;
const ND_NOT: i32 = 11;

const FETCH: i32 = 0;
const STORE: i32 = 1;
const PUSH: i32 = 2;
const ADD: i32 = 3;
const JMP: i32 = 18;
const JZ: i32 = 19;
const PRTC: i32 = 20;
const PRTS: i32 = 21;
const PRTI: i32 = 22;
const HALT: i32 = 23;

const NODE_NAMES: string[] = [
  "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While", "Assign", "Negate", "Not",
  "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual", "Equal",
  "NotEqual", "And", "Or",
];

// opcode for each node type (-1: none); binary operators are nodes 12..24, unary 10..11
const NODE_OP: i32[] = [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 16, 17, 5, 6, 7, 3, 4, 8, 10, 9, 11, 12, 13, 14, 15];

const OP_NAMES: string[] = [
  "fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt", "le", "ge",
  "eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc", "prts", "prti", "halt",
];

// Read a whole file from the preopened directory (fd 3) through WASI.
function readTextFile(name: string): string {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, 0, 2, 0, 0, fdPtr);
  if (err != 0) return "";
  const fd = load<u32>(fdPtr);
  const chunk: i32 = 65536;
  const buf = new ArrayBuffer(chunk);
  const vec = new iovec();
  const nreadPtr = memory.data(4);
  let text = "";
  while (true) {
    vec.buf = changetype<usize>(buf);
    vec.buf_len = chunk;
    if (fd_read(fd, changetype<usize>(vec), 1, nreadPtr) != 0) break;
    const n = load<u32>(nreadPtr);
    if (n == 0) break;
    text += String.UTF8.decodeUnsafe(changetype<usize>(buf), n);
  }
  fd_close(fd);
  return text;
}

// nodes live in parallel arrays; a child is an index, -1 means null
let ndType: i32[] = [];
let ndLeft: i32[] = [];
let ndRight: i32[] = [];
let ndValue: string[] = [];

let code: i32[] = [];
let stringPool: string[] = [];
let globals: string[] = [];
let lines: string[] = [];
let linePos: i32 = 0;
let output: string = "";

function fail(msg: string): void {
  process.stdout.write(msg + "\n");
  process.exit(1);
}

function makeNode(nodeType: i32, left: i32, right: i32, value: string): i32 {
  ndType.push(nodeType);
  ndLeft.push(left);
  ndRight.push(right);
  ndValue.push(value);
  return ndType.length - 1;
}

function emitWord(x: i32): void {
  for (let i: i32 = 0; i < 4; i++) code.push((x >> (8 * i)) & 0xff);
}

function emitWordAt(at: i32, n: i32): void {
  for (let i: i32 = 0; i < 4; i++) code[at + i] = (n >> (8 * i)) & 0xff;
}

function bytesToInt(at: i32): i32 {
  let v: i32 = 0;
  for (let i: i32 = 0; i < 4; i++) v |= code[at + i] << (8 * i);
  return v;
}

function hole(): i32 {
  const t = code.length;
  emitWord(0);
  return t;
}

function fetchVarOffset(name: string): i32 {
  for (let i = 0; i < globals.length; i++) {
    if (globals[i] == name) return i;
  }
  globals.push(name);
  return globals.length - 1;
}

function fetchStringOffset(s: string): i32 {
  for (let i = 0; i < stringPool.length; i++) {
    if (stringPool[i] == s) return i;
  }
  stringPool.push(s);
  return stringPool.length - 1;
}

function codeGen(x: i32): void {
  if (x < 0) return;
  const t = ndType[x];
  if (t == ND_IDENT) {
    code.push(FETCH);
    emitWord(fetchVarOffset(ndValue[x]));
  } else if (t == ND_INTEGER) {
    code.push(PUSH);
    emitWord(I32.parseInt(ndValue[x]));
  } else if (t == ND_STRING) {
    code.push(PUSH);
    emitWord(fetchStringOffset(ndValue[x]));
  } else if (t == ND_ASSIGN) {
    const n = fetchVarOffset(ndValue[ndLeft[x]]);
    codeGen(ndRight[x]);
    code.push(STORE);
    emitWord(n);
  } else if (t == ND_IF) {
    codeGen(ndLeft[x]);                    // expr
    code.push(JZ);                         // if false, jump
    const p1 = hole();                     // make room for jump dest
    const body = ndRight[x];
    codeGen(ndLeft[body]);                 // if true statements
    let p2: i32 = 0;
    if (ndRight[body] >= 0) {
      code.push(JMP);                      // jump over else statements
      p2 = hole();
    }
    emitWordAt(p1, code.length - p1);
    if (ndRight[body] >= 0) {
      codeGen(ndRight[body]);              // else statements
      emitWordAt(p2, code.length - p2);
    }
  } else if (t == ND_WHILE) {
    const p1 = code.length;
    codeGen(ndLeft[x]);
    code.push(JZ);
    const p2 = hole();
    codeGen(ndRight[x]);
    code.push(JMP);                        // jump back to the top
    emitWord(p1 - code.length);
    emitWordAt(p2, code.length - p2);
  } else if (t == ND_SEQUENCE) {
    codeGen(ndLeft[x]);
    codeGen(ndRight[x]);
  } else if (t == ND_PRTC) {
    codeGen(ndLeft[x]);
    code.push(PRTC);
  } else if (t == ND_PRTI) {
    codeGen(ndLeft[x]);
    code.push(PRTI);
  } else if (t == ND_PRTS) {
    codeGen(ndLeft[x]);
    code.push(PRTS);
  } else if (t == ND_NEGATE || t == ND_NOT) {
    codeGen(ndLeft[x]);
    code.push(NODE_OP[t]);
  } else if (t > ND_NOT) {
    codeGen(ndLeft[x]);
    codeGen(ndRight[x]);
    code.push(NODE_OP[t]);
  } else {
    fail("error in code generator - found " + t.toString() + ", expecting operator");
  }
}

function listCode(): void {
  output += "Datasize: " + globals.length.toString() + " Strings: " + stringPool.length.toString() + "\n";
  for (let i = 0; i < stringPool.length; i++) output += stringPool[i] + "\n";
  let pc: i32 = 0;
  while (pc < code.length) {
    output += pc.toString().padStart(4, " ") + " ";
    const op = code[pc];
    pc++;
    if (op == FETCH || op == STORE) {
      output += OP_NAMES[op] + " [" + bytesToInt(pc).toString() + "]\n";
      pc += 4;
    } else if (op == PUSH) {
      output += "push  " + bytesToInt(pc).toString() + "\n";
      pc += 4;
    } else if (op == JMP) {
      output += "jmp    (" + bytesToInt(pc).toString() + ") " + (pc + bytesToInt(pc)).toString() + "\n";
      pc += 4;
    } else if (op == JZ) {
      output += "jz     (" + bytesToInt(pc).toString() + ") " + (pc + bytesToInt(pc)).toString() + "\n";
      pc += 4;
    } else if (op >= ADD && op <= HALT) {
      output += OP_NAMES[op] + "\n";
    } else {
      fail("list_code: Unknown opcode " + op.toString());
    }
  }
}

function loadAst(): i32 {
  let line = "";
  if (linePos < lines.length) {
    line = lines[linePos].trim();
    linePos++;
  }
  const sp = line.indexOf(" ");
  const name = sp < 0 ? line : line.substring(0, sp);
  if (name == ";") return -1;
  let nodeType: i32 = -1;
  for (let t = 0; t < 25; t++) {
    if (NODE_NAMES[t] == name) nodeType = t;
  }
  if (nodeType < 0) fail("Unknown token " + name);
  if (sp >= 0) return makeNode(nodeType, -1, -1, line.substring(sp).trimStart());
  const left = loadAst();
  const right = loadAst();
  return makeNode(nodeType, left, right, "");
}

// the file named by argv[1] (in the preopened folder), else input.txt
const argv = process.argv;
lines = readTextFile(argv.length > 1 ? argv[1] : "input.txt").split("\n");
const root = loadAst();
codeGen(root);
code.push(HALT);
listCode();
process.stdout.write(output);
