// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

const nd_Ident: i32 = 0, nd_String: i32 = 1, nd_Integer: i32 = 2, nd_Sequence: i32 = 3, nd_If: i32 = 4,
  nd_Prtc: i32 = 5, nd_Prts: i32 = 6, nd_Prti: i32 = 7, nd_While: i32 = 8, nd_Assign: i32 = 9,
  nd_Negate: i32 = 10, nd_Not: i32 = 11, nd_Mul: i32 = 12, nd_Div: i32 = 13, nd_Mod: i32 = 14,
  nd_Add: i32 = 15, nd_Sub: i32 = 16, nd_Lss: i32 = 17, nd_Leq: i32 = 18, nd_Gtr: i32 = 19,
  nd_Geq: i32 = 20, nd_Eql: i32 = 21, nd_Neq: i32 = 22, nd_And: i32 = 23, nd_Or: i32 = 24;

// Ordered like the node type numbers above
const names: string[] = [
  "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While",
  "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual",
  "Greater", "GreaterEqual", "Equal", "NotEqual", "And", "Or",
];

class Tree {
  node_type: i32 = 0;
  left: Tree | null = null;
  right: Tree | null = null;
  value: i32 = 0;
}

const string_pool: string[] = [];
const global_names: string[] = [];
const global_values: i32[] = [];
let lines: string[] = [];
let line_no: i32 = 0;
let out: string = "";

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

function fail(msg: string): void {
  process.stdout.write(out + "error: " + msg + "\n");
  process.exit(1);
}

function b2i(b: bool): i32 {
  return b ? 1 : 0;
}

function interp(x: Tree | null): i32 {          /* interpret the parse tree */
  if (x == null) return 0;
  const t: Tree = x;
  const nt = t.node_type;
  if (nt == nd_Integer) return t.value;
  if (nt == nd_Ident) return global_values[t.value];
  if (nt == nd_String) return t.value;

  if (nt == nd_Assign) {
    const v = interp(t.right);
    global_values[changetype<Tree>(t.left).value] = v;
    return v;
  }
  if (nt == nd_Add) return interp(t.left) + interp(t.right);
  if (nt == nd_Sub) return interp(t.left) - interp(t.right);
  if (nt == nd_Mul) return interp(t.left) * interp(t.right);
  if (nt == nd_Div) return interp(t.left) / interp(t.right);
  if (nt == nd_Mod) return interp(t.left) % interp(t.right);
  if (nt == nd_Lss) return b2i(interp(t.left) < interp(t.right));
  if (nt == nd_Gtr) return b2i(interp(t.left) > interp(t.right));
  if (nt == nd_Leq) return b2i(interp(t.left) <= interp(t.right));
  if (nt == nd_Geq) return b2i(interp(t.left) >= interp(t.right));
  if (nt == nd_Eql) return b2i(interp(t.left) == interp(t.right));
  if (nt == nd_Neq) return b2i(interp(t.left) != interp(t.right));
  if (nt == nd_And) return b2i(interp(t.left) != 0 && interp(t.right) != 0);
  if (nt == nd_Or) return b2i(interp(t.left) != 0 || interp(t.right) != 0);
  if (nt == nd_Negate) return -interp(t.left);
  if (nt == nd_Not) return b2i(interp(t.left) == 0);

  if (nt == nd_If) {
    const r = changetype<Tree>(t.right);
    if (interp(t.left) != 0) interp(r.left);
    else interp(r.right);
    return 0;
  }
  if (nt == nd_While) {
    while (interp(t.left) != 0) interp(t.right);
    return 0;
  }
  if (nt == nd_Prtc) {
    out += String.fromCharCode(interp(t.left));
    return 0;
  }
  if (nt == nd_Prti) {
    out += interp(t.left).toString();
    return 0;
  }
  if (nt == nd_Prts) {
    out += string_pool[interp(t.left)];
    return 0;
  }
  if (nt == nd_Sequence) {
    interp(t.left);
    interp(t.right);
    return 0;
  }
  fail("interp: unknown tree type " + nt.toString());
  return 0;
}

function get_enum_value(name: string): i32 {
  for (let i = 0; i < names.length; i++) {
    if (names[i] == name) return i;
  }
  fail("Unknown token " + name);
  return -1;
}

function fetch_string_offset(st: string): i32 {
  let s = "";
  for (let i = 1; i < st.length - 1; i++) {
    const c = st.charCodeAt(i);
    if (c == 92 && i + 2 < st.length && st.charCodeAt(i + 1) == 110) {
      s += "\n";
      i++;
    } else if (c == 92 && i + 2 < st.length && st.charCodeAt(i + 1) == 92) {
      s += "\\";
      i++;
    } else {
      s += st.charAt(i);
    }
  }
  for (let i = 0; i < string_pool.length; i++) {
    if (string_pool[i] == s) return i;
  }
  string_pool.push(s);
  return string_pool.length - 1;
}

function fetch_var_offset(name: string): i32 {
  for (let i = 0; i < global_names.length; i++) {
    if (global_names[i] == name) return i;
  }
  global_names.push(name);
  global_values.push(0);
  return global_names.length - 1;
}

function load_ast(): Tree | null {
  if (line_no >= lines.length) return null;
  const yytext = lines[line_no++].trimEnd();

  // get first token
  const sp = yytext.indexOf(" ");
  const tok = sp < 0 ? yytext : yytext.substring(0, sp);
  if (tok.charCodeAt(0) == 59) return null;
  const node_type = get_enum_value(tok);

  // if there is extra data, get it
  // (String#trim leaves blanks behind on this input, so skip them by hand)
  let q = sp < 0 ? yytext.length : sp;
  while (q < yytext.length && yytext.charCodeAt(q) == 32) q++;
  const p = yytext.substring(q);
  const t = new Tree();
  t.node_type = node_type;
  if (p.length > 0) {
    if (node_type == nd_Ident) t.value = fetch_var_offset(p);
    else if (node_type == nd_Integer) t.value = I32.parseInt(p);
    else if (node_type == nd_String) t.value = fetch_string_offset(p);
    else fail("Unknown node type: " + p);
    return t;
  }

  t.left = load_ast();
  t.right = load_ast();
  return t;
}

const fn: string = process.argv.length > 1 ? process.argv[1] : "input.txt";
const text = readTextFile(fn);
if (text.length == 0) fail("Can't open " + fn);
lines = text.split("\n");
interp(load_ast());
process.stdout.write(out);
