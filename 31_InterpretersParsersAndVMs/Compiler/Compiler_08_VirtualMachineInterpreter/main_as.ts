// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution); reads argv[1] or input.txt through WASI (run with --dir .). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec, args_sizes_get, args_get } from "bindings/wasi_snapshot_preview1";

const FETCH: i32 = 0, STORE: i32 = 1, PUSH: i32 = 2, ADD: i32 = 3, SUB: i32 = 4, MUL: i32 = 5, DIV: i32 = 6, MOD: i32 = 7;
const LT: i32 = 8, GT: i32 = 9, LE: i32 = 10, GE: i32 = 11, EQ: i32 = 12, NE: i32 = 13, AND: i32 = 14, OR: i32 = 15;
const NEG: i32 = 16, NOT: i32 = 17, JMP: i32 = 18, JZ: i32 = 19, PRTC: i32 = 20, PRTS: i32 = 21, PRTI: i32 = 22, HALT: i32 = 23;

const names: string[] = ["fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt", "le", "ge",
  "eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc", "prts", "prti", "halt"];

const code: i32[] = [];
const stringPool: string[] = [];
const wordSize: i32 = 4;
let out = "";

function error(msg: string): void {
  process.stdout.write(msg + "\n");
  process.exit(1);
}

// Read a whole file from the preopened directory (fd 3) through WASI; null when it cannot be opened.
function readTextFile(name: string): string | null {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, 0, 2, 0, 0, fdPtr);
  if (err != 0) return null;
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

// argv[1] through WASI, or "" when there is none
function firstArg(): string {
  const cnt = memory.data(8);
  if (args_sizes_get(cnt, cnt + 4) != 0) return "";
  const argc = load<u32>(cnt);
  const bufSize = load<u32>(cnt + 4);
  if (argc < 2) return "";
  const argv = heap.alloc(<usize>argc * 4);
  const argvBuf = heap.alloc(<usize>bufSize);
  if (args_get(argv, argvBuf) != 0) return "";
  const p = load<u32>(argv + 4);
  let len: i32 = 0;
  while (load<u8>(<usize>p + <usize>len) != 0) len++;
  return String.UTF8.decodeUnsafe(<usize>p, len);
}

function emitWord(x: i32): void {
  for (let i = 0; i < 4; i++) {
    code.push((x >> (8 * i)) & 0xff);
  }
}

function bytesToInt(pc: i32): i32 {
  return code[pc] | (code[pc + 1] << 8) | (code[pc + 2] << 16) | (code[pc + 3] << 24);
}

function b2i(b: bool): i32 {
  return b ? 1 : 0;
}

function runVM(dataSize: i32): void {
  const stack: i32[] = [];
  for (let i = 0; i < dataSize + 1; i++) stack.push(0);
  let pc: i32 = 0;
  while (true) {
    const op = code[pc];
    pc++;
    const n = stack.length;
    if (op == FETCH) { stack.push(stack[bytesToInt(pc)]); pc += wordSize; }
    else if (op == STORE) { const v = stack.pop(); stack[bytesToInt(pc)] = v; pc += wordSize; }
    else if (op == PUSH) { stack.push(bytesToInt(pc)); pc += wordSize; }
    else if (op == ADD) { stack[n - 2] = stack[n - 2] + stack[n - 1]; stack.pop(); }
    else if (op == SUB) { stack[n - 2] = stack[n - 2] - stack[n - 1]; stack.pop(); }
    else if (op == MUL) { stack[n - 2] = stack[n - 2] * stack[n - 1]; stack.pop(); }
    // use C like division semantics
    else if (op == DIV) { stack[n - 2] = stack[n - 2] / stack[n - 1]; stack.pop(); }
    else if (op == MOD) { stack[n - 2] = stack[n - 2] % stack[n - 1]; stack.pop(); }
    else if (op == LT) { stack[n - 2] = b2i(stack[n - 2] < stack[n - 1]); stack.pop(); }
    else if (op == GT) { stack[n - 2] = b2i(stack[n - 2] > stack[n - 1]); stack.pop(); }
    else if (op == LE) { stack[n - 2] = b2i(stack[n - 2] <= stack[n - 1]); stack.pop(); }
    else if (op == GE) { stack[n - 2] = b2i(stack[n - 2] >= stack[n - 1]); stack.pop(); }
    else if (op == EQ) { stack[n - 2] = b2i(stack[n - 2] == stack[n - 1]); stack.pop(); }
    else if (op == NE) { stack[n - 2] = b2i(stack[n - 2] != stack[n - 1]); stack.pop(); }
    else if (op == AND) { stack[n - 2] = b2i(stack[n - 2] != 0 && stack[n - 1] != 0); stack.pop(); }
    else if (op == OR) { stack[n - 2] = b2i(stack[n - 2] != 0 || stack[n - 1] != 0); stack.pop(); }
    else if (op == NEG) { stack[n - 1] = -stack[n - 1]; }
    else if (op == NOT) { stack[n - 1] = b2i(stack[n - 1] == 0); }
    else if (op == JMP) { pc += bytesToInt(pc); }
    else if (op == JZ) {
      if (stack.pop() != 0) { pc += wordSize; } else { pc += bytesToInt(pc); }
    }
    else if (op == PRTC) { out += String.fromCharCode(stack.pop()); }
    else if (op == PRTS) { out += stringPool[stack.pop()]; }
    else if (op == PRTI) { out += stack.pop().toString(); }
    else if (op == HALT) { return; }
  }
}

function strTrans(srce: string): string {
  let dest = "";
  let i = 0;
  while (i < srce.length) {
    if (srce.charCodeAt(i) == 92 && i + 1 < srce.length) {
      if (srce.charCodeAt(i + 1) == 110) {
        dest += "\n";
        i += 2;
      } else if (srce.charCodeAt(i + 1) == 92) {
        dest += "\\";
        i += 2;
      }
    } else {
      dest += srce.charAt(i);
      i++;
    }
  }
  return dest;
}

function isSpace(c: i32): bool {
  return c == 32 || c == 9 || c == 13;
}

function fields(line: string): string[] {
  const result: string[] = [];
  let i = 0;
  while (i < line.length) {
    while (i < line.length && isSpace(line.charCodeAt(i))) i++;
    if (i >= line.length) break;
    const start = i;
    while (i < line.length && !isSpace(line.charCodeAt(i))) i++;
    result.push(line.substring(start, i));
  }
  return result;
}

// the integer in text such as "12", "-51", "[0]" or "(43)"
function parseNum(s: string): i32 {
  let neg = false;
  let v: i32 = 0;
  for (let i = 0; i < s.length; i++) {
    const c = s.charCodeAt(i);
    if (c == 45) neg = true;
    else if (c >= 48 && c <= 57) v = v * 10 + (c - 48);
  }
  return neg ? -v : v;
}

// drop the double quotes at both ends of a string-pool line
function unquote(s: string): string {
  let a = 0;
  let b = s.length;
  while (a < b && (s.charCodeAt(a) == 34 || isSpace(s.charCodeAt(a)))) a++;
  while (b > a && (s.charCodeAt(b - 1) == 34 || s.charCodeAt(b - 1) == 13)) b--;
  return s.substring(a, b);
}

function loadCode(text: string): i32 {
  const lines = text.split("\n");
  let ln = 0;
  const first = lines[ln++];
  if (first.length == 0) error("empty line");
  const lineList = fields(first);
  const dataSize = parseNum(lineList[1]);
  const nStrings = parseNum(lineList[3]);

  for (let i = 0; i < nStrings; i++) {
    stringPool.push(strTrans(unquote(lines[ln++])));
  }

  for (; ln < lines.length; ln++) {
    const parts = fields(lines[ln]);
    if (parts.length == 0) continue;
    const offset = parseNum(parts[0]);
    const instr = parts[1];
    let opcode: i32 = -1;
    for (let k = 0; k < names.length; k++) {
      if (names[k] == instr) {
        opcode = k;
        break;
      }
    }
    if (opcode < 0) error("Unknown instruction " + instr + " at " + offset.toString());
    code.push(opcode);
    if (opcode == JMP || opcode == JZ) {
      const p = parseNum(parts[3]);
      emitWord(p - (offset + 1));
    } else if (opcode == PUSH) {
      emitWord(parseNum(parts[2]));
    } else if (opcode == FETCH || opcode == STORE) {
      emitWord(parseNum(parts[2]));
    }
  }
  return dataSize;
}

let name = firstArg();
if (name.length == 0) name = "input.txt";
const text = readTextFile(name);
if (text === null) error("Can't open " + name);
const dataSize = loadCode(text!);
runVM(dataSize);
process.stdout.write(out);
