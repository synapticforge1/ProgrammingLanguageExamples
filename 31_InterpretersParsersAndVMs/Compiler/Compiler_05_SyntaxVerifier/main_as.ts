// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from argv[1] when given, otherwise input.txt, through WASI (run with --dir .); a result flag replaces C's longjmp.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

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

let src: string = ""; // the statement being checked
let pos: i32 = 0;     // current position in it

function ch(i: i32): i32 {
  return i < src.length ? src.charCodeAt(i) : 0;
}

function isSpace(c: i32): bool { return c == 32 || (c >= 9 && c <= 13); }
function isDigit(c: i32): bool { return c >= 48 && c <= 57; }
function isAlpha(c: i32): bool { return (c >= 97 && c <= 122) || (c >= 65 && c <= 90); }
function isAlnum(c: i32): bool { return isDigit(c) || isAlpha(c); }

function at(c: string): bool {
  if (ch(pos) == c.charCodeAt(0)) {
    pos++;
    return true;
  }
  return false;
}

function test(s: string): bool {
  const n = s.length;
  if (pos + n > src.length) return false;
  for (let k = 0; k < n; k++) {
    if (src.charCodeAt(pos + k) != s.charCodeAt(k)) return false;
  }
  return !isAlnum(ch(pos + n)) && ch(pos + n) != 95;
}

function isWord(s: string): bool {
  if (test(s)) {
    pos += s.length;
    return true;
  }
  return false;
}

// fail prints the error report and returns false so the callers can stop.
function fail(message: string): bool {
  process.stdout.write("false  " + src + "\n" + " ".repeat(pos + 7) + "^ " + message + "\n");
  return false;
}

function skipSpace(): void {
  while (isSpace(ch(pos))) pos++;
}

function expr(level: i32): bool {
  skipSpace();
  if (at("(")) {
    if (!expr(0)) return false;
    if (!at(")")) return fail("missing close paren");
  } else if (level <= 4 && isWord("not")) {
    if (!expr(6)) return false;
  } else if (test("or") || test("and") || test("not")) {
    return fail("expected a primary, found an operator");
  } else if (isDigit(ch(pos))) {
    while (isDigit(ch(pos))) pos++;
  } else if (isAlpha(ch(pos))) {
    while (isAlnum(ch(pos)) || ch(pos) == 95) pos++;
  } else {
    return fail("expected a primary");
  }

  while (true) { // then look for zero or more valid following operators
    skipSpace();
    if (level <= 2 && isWord("or")) {
      if (!expr(3)) return false;
    } else if (level <= 3 && isWord("and")) {
      if (!expr(4)) return false;
    } else if (level <= 4 && (at("=") || at("<"))) {
      if (!expr(5)) return false;
    } else if (level == 5 && (ch(pos) == 61 || ch(pos) == 60)) {
      return fail("non-associative");
    } else if (level <= 6 && (at("+") || at("-"))) {
      if (!expr(7)) return false;
    } else if (level <= 7 && (at("*") || at("/"))) {
      if (!expr(8)) return false;
    } else {
      break;
    }
  }
  return true;
}

function parse(source: string): void {
  src = source;
  pos = 0;
  if (!expr(0)) return;
  if (pos < src.length) {
    fail("unexpected character following valid parse");
    return;
  }
  process.stdout.write(" true  " + src + "\n");
}

const args = process.argv;
const path: string = args.length > 1 ? args[1] : "input.txt";
const lines = readTextFile(path).split("\n");
for (let i = 0; i < lines.length; i++) {
  let line = lines[i];
  if (line.length > 0 && line.charCodeAt(line.length - 1) == 13) line = line.substring(0, line.length - 1);
  if (line.length > 0) parse(line);
}
