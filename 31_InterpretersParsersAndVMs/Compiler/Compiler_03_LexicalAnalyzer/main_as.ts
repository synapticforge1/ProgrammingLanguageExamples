// Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads input.txt through WASI (no command-line argument is read).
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

const allSyms: string[] = [
  "End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract",
  "Op_negate", "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal",
  "Op_equal", "Op_notequal", "Op_assign", "Op_and", "Op_or", "Keyword_if",
  "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen",
  "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier",
  "Integer", "String"
];
const tkEOI: i32 = 0, tkMul: i32 = 1, tkDiv: i32 = 2, tkMod: i32 = 3, tkAdd: i32 = 4, tkSub: i32 = 5,
  tkNot: i32 = 7, tkLss: i32 = 8, tkLeq: i32 = 9, tkGtr: i32 = 10, tkGeq: i32 = 11, tkEq: i32 = 12,
  tkNeq: i32 = 13, tkAssign: i32 = 14, tkAnd: i32 = 15, tkOr: i32 = 16, tkIf: i32 = 17, tkElse: i32 = 18,
  tkWhile: i32 = 19, tkPrint: i32 = 20, tkPutc: i32 = 21, tkLparen: i32 = 22, tkRparen: i32 = 23,
  tkLbrace: i32 = 24, tkRbrace: i32 = 25, tkSemi: i32 = 26, tkComma: i32 = 27, tkIdent: i32 = 28,
  tkInteger: i32 = 29, tkString: i32 = 30;

class Tok {
  tok: i32;
  line: i32;
  col: i32;
  n: i32 = 0;
  text: string = "";
  constructor(tok: i32, line: i32, col: i32) {
    this.tok = tok;
    this.line = line;
    this.col = col;
  }
}

let src: string = "";
let pos: i32 = 0;
let theCh: i32 = 32; // dummy first char - but it must be a space; -1 means end of input
let theCol: i32 = 0;
let theLine: i32 = 1;

// show error and exit
function fail(line: i32, col: i32, msg: string): void {
  console.log(line.toString() + " " + col.toString() + " " + msg);
  process.exit(1);
}

// get the next character from the input
function nextCh(): i32 {
  if (pos < src.length) {
    theCh = src.charCodeAt(pos);
    pos++;
  } else {
    theCh = -1;
  }
  theCol++;
  if (theCh == 10) {
    theLine++;
    theCol = 0;
  }
  return theCh;
}

function isDigit(c: i32): bool { return c >= 48 && c <= 57; }
function isAlnum(c: i32): bool { return isDigit(c) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122); }
function isSpace(c: i32): bool { return c == 32 || (c >= 9 && c <= 13); }

function keyword(text: string): i32 {
  if (text == "if") return tkIf;
  if (text == "else") return tkElse;
  if (text == "print") return tkPrint;
  if (text == "putc") return tkPutc;
  if (text == "while") return tkWhile;
  return -1;
}

function symbol(c: i32): i32 {
  if (c == 123) return tkLbrace; // {
  if (c == 125) return tkRbrace; // }
  if (c == 40) return tkLparen; // (
  if (c == 41) return tkRparen; // )
  if (c == 43) return tkAdd; // +
  if (c == 45) return tkSub; // -
  if (c == 42) return tkMul; // *
  if (c == 37) return tkMod; // %
  if (c == 59) return tkSemi; // ;
  if (c == 44) return tkComma; // ,
  return -1;
}

// 'x' - character constants
function charLit(errLine: i32, errCol: i32): Tok {
  nextCh(); // skip opening quote
  let n: i32 = theCh;
  if (theCh == 39) {
    fail(errLine, errCol, "empty character constant");
  } else if (theCh == 92) {
    nextCh();
    if (theCh == 110) {
      n = 10;
    } else if (theCh == 92) {
      n = 92;
    } else {
      fail(errLine, errCol, "unknown escape sequence");
    }
  }
  if (nextCh() != 39) {
    fail(errLine, errCol, "multi-character constant");
  }
  nextCh();
  const t = new Tok(tkInteger, errLine, errCol);
  t.n = n;
  return t;
}

// "string" (the text keeps its escapes, as the task output shows them)
function stringLit(start: i32, errLine: i32, errCol: i32): Tok {
  const first = pos; // index after the opening quote
  while (nextCh() != start) {
    if (theCh == -1) fail(errLine, errCol, "EOF while scanning string literal");
    if (theCh == 10) fail(errLine, errCol, "EOL while scanning string literal");
    if (theCh == 92) {
      nextCh();
      if (theCh != 110 && theCh != 92) fail(errLine, errCol, "escape sequence unknown");
    }
  }
  const t = new Tok(tkString, errLine, errCol);
  t.text = src.substring(first, pos - 1);
  nextCh();
  return t;
}

// handle identifiers and integers
function identOrInt(errLine: i32, errCol: i32): Tok {
  let isNumber = true;
  const first = pos - 1;
  while (isAlnum(theCh) || theCh == 95) {
    if (!isDigit(theCh)) isNumber = false;
    nextCh();
  }
  const last = theCh == -1 ? pos : pos - 1; // index after the last character read
  if (last == first) fail(errLine, errCol, "ident_or_int: unrecognized character");
  const text = src.substring(first, last);
  if (isDigit(text.charCodeAt(0))) {
    if (!isNumber) fail(errLine, errCol, "invalid number: " + text);
    const t = new Tok(tkInteger, errLine, errCol);
    t.n = I32.parseInt(text);
    return t;
  }
  const k = keyword(text);
  if (k >= 0) return new Tok(k, errLine, errCol);
  const t = new Tok(tkIdent, errLine, errCol);
  t.text = text;
  return t;
}

// look ahead for '>=', etc.
function follow(expect: i32, ifyes: i32, ifno: i32, errLine: i32, errCol: i32): Tok {
  if (nextCh() == expect) {
    nextCh();
    return new Tok(ifyes, errLine, errCol);
  }
  if (ifno == tkEOI) fail(errLine, errCol, "follow: unrecognized character");
  return new Tok(ifno, errLine, errCol);
}

// return the next token
function gettok(): Tok {
  while (true) {
    while (isSpace(theCh)) nextCh();
    const errLine = theLine;
    const errCol = theCol;
    if (theCh == -1) return new Tok(tkEOI, errLine, errCol);
    if (theCh == 47) { // /
      if (nextCh() != 42) return new Tok(tkDiv, errLine, errCol);
      // comment found
      nextCh();
      let closed = false;
      while (!closed) {
        if (theCh == 42) {
          if (nextCh() == 47) {
            nextCh();
            closed = true;
          }
        } else if (theCh == -1) {
          fail(errLine, errCol, "EOF in comment");
        } else {
          nextCh();
        }
      }
      continue;
    }
    if (theCh == 39) return charLit(errLine, errCol); // '
    if (theCh == 60) return follow(61, tkLeq, tkLss, errLine, errCol); // <
    if (theCh == 62) return follow(61, tkGeq, tkGtr, errLine, errCol); // >
    if (theCh == 61) return follow(61, tkEq, tkAssign, errLine, errCol); // =
    if (theCh == 33) return follow(61, tkNeq, tkNot, errLine, errCol); // !
    if (theCh == 38) return follow(38, tkAnd, tkEOI, errLine, errCol); // &
    if (theCh == 124) return follow(124, tkOr, tkEOI, errLine, errCol); // |
    if (theCh == 34) return stringLit(theCh, errLine, errCol); // "
    const sym = symbol(theCh);
    if (sym >= 0) {
      nextCh();
      return new Tok(sym, errLine, errCol);
    }
    return identOrInt(errLine, errCol);
  }
  return new Tok(tkEOI, 0, 0);
}

src = readTextFile("input.txt");
while (true) {
  const t = gettok();
  let out = t.line.toString().padStart(5, " ") + "  " + t.col.toString().padStart(5, " ") + " " + allSyms[t.tok].padEnd(14, " ");
  if (t.tok == tkInteger) {
    out += " " + t.n.toString();
  } else if (t.tok == tkIdent) {
    out += " " + t.text;
  } else if (t.tok == tkString) {
    out += " \"" + t.text + "\"";
  }
  console.log(out);
  if (t.tok == tkEOI) break;
}
