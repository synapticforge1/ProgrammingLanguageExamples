// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution); AssemblyScript has no eval, so a small recursive-descent evaluator reads the infix text (single-letter variables; & binds tighter than ^, ^ tighter than |; parentheses). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { fd_read, fd_write, iovec } from "bindings/wasi_snapshot_preview1";

function out(s: string): void {
  const buf = String.UTF8.encode(s);
  const vec = new iovec();
  vec.buf = changetype<usize>(buf);
  vec.buf_len = buf.byteLength;
  fd_write(1, changetype<usize>(vec), 1, memory.data(4));
}

// all of stdin is read through WASI fd_read (file descriptor 0), then taken one line per prompt
function readAll(): string {
  const chunk: i32 = 4096;
  const buf = new ArrayBuffer(chunk);
  const vec = new iovec();
  const nreadPtr = memory.data(4);
  let text = "";
  while (true) {
    vec.buf = changetype<usize>(buf);
    vec.buf_len = chunk;
    if (fd_read(0, changetype<usize>(vec), 1, nreadPtr) != 0) break;
    const n = load<u32>(nreadPtr);
    if (n == 0) break;
    text += String.UTF8.decodeUnsafe(changetype<usize>(buf), n);
  }
  return text;
}

class Evaluator {
  pos: i32 = 0;
  constructor(public text: string, public env: StaticArray<i32>) {}

  peek(): i32 {
    while (this.pos < this.text.length && this.text.charCodeAt(this.pos) == 32) this.pos++;
    return this.pos < this.text.length ? this.text.charCodeAt(this.pos) : 0;
  }

  parseOr(): i32 {
    let v = this.parseXor();
    while (this.peek() == 124) { this.pos++; v |= this.parseXor(); }
    return v;
  }

  parseXor(): i32 {
    let v = this.parseAnd();
    while (this.peek() == 94) { this.pos++; v ^= this.parseAnd(); }
    return v;
  }

  parseAnd(): i32 {
    let v = this.parseAtom();
    while (this.peek() == 38) { this.pos++; v &= this.parseAtom(); }
    return v;
  }

  parseAtom(): i32 {
    const c = this.peek();
    this.pos++;
    if (c == 40) {
      const v = this.parseOr();
      this.peek();
      this.pos++; // the closing parenthesis
      return v;
    }
    return this.env[c];
  }
}

const inputLines: string[] = readAll().split("\n");
for (let k = 0; ; k++) {
  out("\nBoolean expression: ");
  const bexp = k < inputLines.length ? inputLines[k].trim() : "";
  if (bexp.length == 0) break;
  const names: i32[] = [];
  for (let i = 0; i < bexp.length; i++) {
    const c = bexp.charCodeAt(i);
    if (c >= 65 && c <= 90 && names.indexOf(c) < 0) names.push(c);
  }
  let head = "";
  for (let i = 0; i < names.length; i++) head += (i > 0 ? " " : "") + String.fromCharCode(names[i]);
  out("\n" + head + " : " + bexp + "\n");
  for (let mask = 0; mask < (1 << names.length); mask++) {
    const env = new StaticArray<i32>(256);
    let row = "";
    for (let i = 0; i < names.length; i++) {
      const v = (mask >> (names.length - 1 - i)) & 1;
      env[names[i]] = v;
      row += (i > 0 ? " " : "") + v.toString();
    }
    out(row + " : " + new Evaluator(bexp, env).parseOr().toString() + "\n");
  }
}
out("\nThank you\n");
