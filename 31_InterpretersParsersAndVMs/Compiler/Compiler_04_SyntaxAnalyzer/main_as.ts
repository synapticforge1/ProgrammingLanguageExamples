// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. Reads argv[1] or input.txt through WASI. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

const TK_EOI: i32 = 0;
const TK_SUB: i32 = 5;
const TK_ADD: i32 = 4;
const TK_NEGATE: i32 = 6;
const TK_NOT: i32 = 7;
const TK_ASSIGN: i32 = 14;
const TK_IF: i32 = 17;
const TK_ELSE: i32 = 18;
const TK_WHILE: i32 = 19;
const TK_PRINT: i32 = 20;
const TK_PUTC: i32 = 21;
const TK_LPAREN: i32 = 22;
const TK_RPAREN: i32 = 23;
const TK_LBRACE: i32 = 24;
const TK_RBRACE: i32 = 25;
const TK_SEMI: i32 = 26;
const TK_COMMA: i32 = 27;
const TK_IDENT: i32 = 28;
const TK_INTEGER: i32 = 29;
const TK_STRING: i32 = 30;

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

const TOKEN_NAMES: string[] = ["End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract",
  "Op_negate", "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal", "Op_equal", "Op_notequal",
  "Op_assign", "Op_and", "Op_or", "Keyword_if", "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc",
  "LeftParen", "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier", "Integer", "String"];

const NODE_NAMES: string[] = ["Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While",
  "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater",
  "GreaterEqual", "Equal", "NotEqual", "And", "Or"];

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
const PRECEDENCE: i32[] = [-1, 13, 13, 13, 12, 12, 14, 14, 10, 10, 10, 10, 9, 9, -1, 5, 4,
  -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1];
// node type made for each binary operator token
const BINARY_NODE: i32[] = [-1, 12, 13, 14, 15, 16, -1, -1, 17, 18, 19, 20, 21, 22, -1, 23, 24];

function isBinary(t: i32): bool {
  return PRECEDENCE[t] >= 4 && PRECEDENCE[t] <= 13;
}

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

// the current token and the token list
let tokTok: i32[] = [];
let tokLn: i32[] = [];
let tokCol: i32[] = [];
let tokText: string[] = [];
let pos: i32 = 0;
let curTok: i32 = 0;
let curLn: i32 = 0;
let curCol: i32 = 0;
let curText: string = "";

// nodes live in parallel arrays; a child is an index, -1 means null
let ndType: i32[] = [];
let ndLeft: i32[] = [];
let ndRight: i32[] = [];
let ndValue: string[] = [];

function reportError(line: i32, col: i32, msg: string): void {
  process.stderr.write("(" + line.toString() + ", " + col.toString() + ") error : " + msg + "\n");
  process.exit(1);
}

function isWs(c: i32): bool {
  return c == 32 || c == 9 || c == 13;
}

function toInt(s: string): i32 {
  let v: i32 = 0;
  for (let i = 0; i < s.length; i++) v = v * 10 + (s.charCodeAt(i) - 48);
  return v;
}

function loadTokens(text: string): void {
  const lines = text.split("\n");
  for (let n = 0; n < lines.length; n++) {
    const line = lines[n];
    // {lineno} {colno} token optional, separated by runs of spaces
    let i = 0;
    const f: string[] = [];
    for (let k = 0; k < 3; k++) {
      while (i < line.length && isWs(line.charCodeAt(i))) i++;
      const start = i;
      while (i < line.length && !isWs(line.charCodeAt(i))) i++;
      f.push(line.substring(start, i));
    }
    if (f[2].length == 0) continue;
    let end = line.length;
    while (end > i && isWs(line.charCodeAt(end - 1))) end--;
    while (i < end && isWs(line.charCodeAt(i))) i++;
    const tok = TOKEN_NAMES.indexOf(f[2]);
    if (tok < 0) reportError(0, 0, "Unknown token " + f[2]);
    tokTok.push(tok);
    tokLn.push(toInt(f[0]));
    tokCol.push(toInt(f[1]));
    tokText.push(line.substring(i, end));
  }
}

function getTok(): void {
  if (pos < tokTok.length) {
    curTok = tokTok[pos];
    curLn = tokLn[pos];
    curCol = tokCol[pos];
    curText = tokText[pos];
    pos++;
  } else {
    curTok = TK_EOI;
    curLn = 0;
    curCol = 0;
    curText = "";
  }
}

function makeNode(type: i32, left: i32, right: i32): i32 {
  ndType.push(type);
  ndLeft.push(left);
  ndRight.push(right);
  ndValue.push("");
  return ndType.length - 1;
}

function makeLeaf(type: i32, value: string): i32 {
  ndType.push(type);
  ndLeft.push(-1);
  ndRight.push(-1);
  ndValue.push(value);
  return ndType.length - 1;
}

function expect(msg: string, s: i32): void {
  if (curTok == s) {
    getTok();
    return;
  }
  reportError(curLn, curCol, msg + ": Expecting '" + TOKEN_NAMES[s] + "', found '" + TOKEN_NAMES[curTok] + "'");
}

function expr(p: i32): i32 {
  let x: i32 = -1;
  if (curTok == TK_LPAREN) {
    x = parenExpr();
  } else if (curTok == TK_SUB || curTok == TK_ADD) {
    const op = curTok;
    getTok();
    const node = expr(PRECEDENCE[TK_NEGATE]);
    x = op == TK_SUB ? makeNode(ND_NEGATE, node, -1) : node;
  } else if (curTok == TK_NOT) {
    getTok();
    const node = expr(PRECEDENCE[TK_NOT]);
    x = makeNode(ND_NOT, node, -1);
  } else if (curTok == TK_IDENT) {
    x = makeLeaf(ND_IDENT, curText);
    getTok();
  } else if (curTok == TK_INTEGER) {
    x = makeLeaf(ND_INTEGER, curText);
    getTok();
  } else {
    reportError(curLn, curCol, "Expecting a primary, found: " + TOKEN_NAMES[curTok]);
  }
  while (isBinary(curTok) && PRECEDENCE[curTok] >= p) {
    const op = curTok;
    getTok();
    const node = expr(PRECEDENCE[op] + 1);
    x = makeNode(BINARY_NODE[op], x, node);
  }
  return x;
}

function parenExpr(): i32 {
  expect("parenExpr", TK_LPAREN);
  const t = expr(0);
  expect("parenExpr", TK_RPAREN);
  return t;
}

function stmt(): i32 {
  let t: i32 = -1;
  if (curTok == TK_IF) {
    getTok();
    const e = parenExpr();
    const s = stmt();
    let s2: i32 = -1;
    if (curTok == TK_ELSE) {
      getTok();
      s2 = stmt();
    }
    const inner = makeNode(ND_IF, s, s2);
    t = makeNode(ND_IF, e, inner);
  } else if (curTok == TK_PUTC) {
    getTok();
    const e = parenExpr();
    t = makeNode(ND_PRTC, e, -1);
    expect("Putc", TK_SEMI);
  } else if (curTok == TK_PRINT) {
    getTok();
    expect("Print", TK_LPAREN);
    while (true) {
      let e: i32;
      if (curTok == TK_STRING) {
        const leaf = makeLeaf(ND_STRING, curText);
        e = makeNode(ND_PRTS, leaf, -1);
        getTok();
      } else {
        const x = expr(0);
        e = makeNode(ND_PRTI, x, -1);
      }
      t = makeNode(ND_SEQUENCE, t, e);
      if (curTok != TK_COMMA) break;
      getTok();
    }
    expect("Print", TK_RPAREN);
    expect("Print", TK_SEMI);
  } else if (curTok == TK_SEMI) {
    getTok();
  } else if (curTok == TK_IDENT) {
    const v = makeLeaf(ND_IDENT, curText);
    getTok();
    expect("assign", TK_ASSIGN);
    const e = expr(0);
    t = makeNode(ND_ASSIGN, v, e);
    expect("assign", TK_SEMI);
  } else if (curTok == TK_WHILE) {
    getTok();
    const e = parenExpr();
    const s = stmt();
    t = makeNode(ND_WHILE, e, s);
  } else if (curTok == TK_LBRACE) {
    getTok();
    while (curTok != TK_RBRACE && curTok != TK_EOI) {
      const s = stmt();
      t = makeNode(ND_SEQUENCE, t, s);
    }
    expect("Lbrace", TK_RBRACE);
  } else if (curTok == TK_EOI) {
    // nothing
  } else {
    reportError(curLn, curCol, "expecting start of statement, found '" + TOKEN_NAMES[curTok] + "'");
  }
  return t;
}

function parse(): i32 {
  let t: i32 = -1;
  getTok();
  do {
    const s = stmt();
    t = makeNode(ND_SEQUENCE, t, s);
  } while (curTok != TK_EOI);
  return t;
}

let output: string = "";

function prtAst(t: i32): void {
  if (t < 0) {
    output += ";\n";
    return;
  }
  const name = NODE_NAMES[ndType[t]];
  const ty = ndType[t];
  if (ty == ND_IDENT || ty == ND_INTEGER || ty == ND_STRING) {
    let padded = name;
    while (padded.length < 14) padded += " ";
    output += padded + ndValue[t] + "\n";
  } else {
    output += name + "\n";
    prtAst(ndLeft[t]);
    prtAst(ndRight[t]);
  }
}

// the file named by argv[1] (in the preopened folder), else input.txt
const argv = process.argv;
loadTokens(readTextFile(argv.length > 1 ? argv[1] : "input.txt"));
prtAst(parse());
process.stdout.write(output);
