// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

const MAX_INCLUDE_DEPTH: i32 = 5;

class Macro {
  params: string[] = [];
  expr: string = "";
}

class Define {
  ok: bool = false;
  hasParams: bool = false;
  name: string = "";
  params: string = "";
  expr: string = "";
}

const constants = new Map<string, string>();
const macros = new Map<string, Macro>();
let output: string = "";

function isWord(c: i32): bool {
  return (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || (c >= 48 && c <= 57) || c == 95;
}
function isIdentStart(c: i32): bool {
  return (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || c == 95;
}
function isParamChar(c: i32): bool {
  return isWord(c) || c == 46 || c == 44 || c == 32 || c == 9;
}

function fail(message: string): void {
  process.stderr.write(message + "\n");
  process.exit(1);
}

// Read a whole file from the preopened directory (fd 3) through WASI.
function readTextFile(name: string): string {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, 0, 2, 0, 0, fdPtr);
  if (err != 0) {
    fail("cannot read " + name);
    return "";
  }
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

// #include "file" -> file name, or "" when the line is not an include
function matchInclude(line: string): string {
  if (!line.startsWith("#include")) return "";
  let i: i32 = 8;
  const n: i32 = line.length;
  if (i >= n || (line.charCodeAt(i) != 32 && line.charCodeAt(i) != 9)) return "";
  while (i < n && (line.charCodeAt(i) == 32 || line.charCodeAt(i) == 9)) i++;
  if (i >= n || line.charCodeAt(i) != 34) return "";
  i++;
  const b = i;
  if (i >= n || !isIdentStart(line.charCodeAt(i))) return "";
  while (i < n && (isWord(line.charCodeAt(i)) || line.charCodeAt(i) == 46)) i++;
  if (i >= n || line.charCodeAt(i) != 34) return "";
  const name = line.substring(b, i);
  i++;
  while (i < n && (line.charCodeAt(i) == 32 || line.charCodeAt(i) == 9)) i++;
  return i == n ? name : "";
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR
function matchDefine(line: string): Define {
  const d = new Define();
  if (!line.startsWith("#define")) return d;
  let i: i32 = 7;
  const n: i32 = line.length;
  if (i >= n || (line.charCodeAt(i) != 32 && line.charCodeAt(i) != 9)) return d;
  while (i < n && (line.charCodeAt(i) == 32 || line.charCodeAt(i) == 9)) i++;
  if (i >= n || !isIdentStart(line.charCodeAt(i))) return d;
  const b = i;
  while (i < n && isWord(line.charCodeAt(i))) i++;
  d.name = line.substring(b, i);
  if (i < n && line.charCodeAt(i) == 40) {
    i++;
    const pb = i;
    while (i < n && isParamChar(line.charCodeAt(i))) i++;
    if (i >= n || line.charCodeAt(i) != 41) return d;
    d.params = line.substring(pb, i);
    d.hasParams = true;
    i++;
  }
  if (i >= n || line.charCodeAt(i) != 32) return d;
  while (i < n && line.charCodeAt(i) == 32) i++;
  d.expr = line.substring(i);
  d.ok = true;
  return d;
}

function parseParameters(params: string): string[] {
  const parts = params.split(",");
  for (let i = 0; i < parts.length; i++) parts[i] = parts[i].trim();
  return parts;
}

// Replaces whole words by the macro's argument (useParams) or the constant of that name.
function mapWords(text: string, params: string[], args: string[], useParams: bool): string {
  let res = "";
  let i: i32 = 0;
  const n: i32 = text.length;
  while (i < n) {
    if (isWord(text.charCodeAt(i))) {
      let j = i;
      while (j < n && isWord(text.charCodeAt(j))) j++;
      const w = text.substring(i, j);
      let rep = w;
      if (useParams) {
        for (let k = params.length - 1; k >= 0; k--) {
          if (params[k] == w) {
            rep = args[k];
            break;
          }
        }
      } else if (constants.has(w)) {
        rep = constants.get(w);
      }
      res += rep;
      i = j;
    } else {
      res += text.charAt(i);
      i++;
    }
  }
  return res;
}

function expandCall(name: string, paramText: string, original: string): string {
  const args = parseParameters(paramText);
  if (!macros.has(name)) return original;
  const m = macros.get(name);
  if (args.length != m.params.length) return original;
  const body = mapWords(m.expr, m.params, args, true);
  return mapWords(body, [], [], false);
}

function expandLiteral(text: string): string {
  let res = "";
  const n: i32 = text.length;
  let i: i32 = 0;
  while (i < n) {
    if (text.charCodeAt(i) == 35) {
      let j = i + 1;
      if (j < n && isIdentStart(text.charCodeAt(j))) {
        while (j < n && isWord(text.charCodeAt(j))) j++;
        const name = text.substring(i + 1, j);
        if (j < n && text.charCodeAt(j) == 40) {
          j++;
          const b = j;
          while (j < n && isParamChar(text.charCodeAt(j))) j++;
          if (j + 1 < n && text.charCodeAt(j) == 41 && text.charCodeAt(j + 1) == 35) {
            res += expandCall(name, text.substring(b, j), text.substring(i, j + 2));
            i = j + 2;
            continue;
          }
        }
      }
      res += "#";
      i++;
    } else {
      res += text.charAt(i);
      i++;
    }
  }
  return res;
}

function preprocess(source: string, depth: i32): void {
  const lines = source.split("\n");
  const endsWithNewline = source.endsWith("\n");
  let count: i32 = lines.length;
  if (lines[count - 1].length == 0) count--;
  for (let n: i32 = 0; n < count; n++) {
    const line = lines[n];
    const inc = matchInclude(line);
    if (inc.length > 0) {
      if (depth + 1 > MAX_INCLUDE_DEPTH) fail("maximum include depth reached");
      preprocess(readTextFile(inc), depth + 1);
      continue;
    }
    const d = matchDefine(line);
    if (d.ok) {
      if (!d.hasParams) {
        if (constants.has(d.name)) fail("illegal constant redefinition '" + d.name + "'");
        constants.set(d.name, d.expr);
      } else {
        if (macros.has(d.name)) fail("illegal macro redefinition '" + d.name + "'");
        const m = new Macro();
        m.params = parseParameters(d.params);
        m.expr = d.expr;
        macros.set(d.name, m);
      }
      continue;
    }
    output += expandLiteral(line);
    if (n < count - 1 || endsWithNewline) output += "\n";
  }
}

// WASI arguments: argv[1], when given, names the input file.
const argv = process.argv;
const infile = argv.length > 1 ? argv[1] : "input.txt";
preprocess(readTextFile(infile), 0);
process.stdout.write(output);
