// Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

const allSyms = [
  'End_of_input', 'Op_multiply', 'Op_divide', 'Op_mod', 'Op_add', 'Op_subtract',
  'Op_negate', 'Op_not', 'Op_less', 'Op_lessequal', 'Op_greater', 'Op_greaterequal',
  'Op_equal', 'Op_notequal', 'Op_assign', 'Op_and', 'Op_or', 'Keyword_if',
  'Keyword_else', 'Keyword_while', 'Keyword_print', 'Keyword_putc', 'LeftParen',
  'RightParen', 'LeftBrace', 'RightBrace', 'Semicolon', 'Comma', 'Identifier',
  'Integer', 'String'
];
const tkEOI = 0, tkMul = 1, tkDiv = 2, tkMod = 3, tkAdd = 4, tkSub = 5, tkNot = 7,
    tkLss = 8, tkLeq = 9, tkGtr = 10, tkGeq = 11, tkEq = 12, tkNeq = 13, tkAssign = 14,
    tkAnd = 15, tkOr = 16, tkIf = 17, tkElse = 18, tkWhile = 19, tkPrint = 20, tkPutc = 21,
    tkLparen = 22, tkRparen = 23, tkLbrace = 24, tkRbrace = 25, tkSemi = 26, tkComma = 27,
    tkIdent = 28, tkInteger = 29, tkString = 30;

// single character only symbols
const symbols = {
  '{': tkLbrace, '}': tkRbrace, '(': tkLparen, ')': tkRparen, '+': tkAdd, '-': tkSub,
  '*': tkMul, '%': tkMod, ';': tkSemi, ',': tkComma
};
const keyWords = {'if': tkIf, 'else': tkElse, 'print': tkPrint, 'putc': tkPutc, 'while': tkWhile};

String src = '';
int pos = 0;
String theCh = ' '; // dummy first char - but it must be a space
int theCol = 0;
int theLine = 1;

class Tok {
  final int tok, line, col;
  final Object? value;
  Tok(this.tok, this.line, this.col, [this.value]);
}

// show error and exit
Never error(int line, int col, String msg) {
  stdout.writeln('$line $col $msg');
  exit(1);
}

// get the next character from the input ('' at the end)
String nextCh() {
  theCh = pos < src.length ? src[pos++] : '';
  theCol++;
  if (theCh == '\n') {
    theLine++;
    theCol = 0;
  }
  return theCh;
}

bool isDigit(String c) => c.isNotEmpty && c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;
bool isAlnum(String c) {
  if (c.isEmpty) return false;
  final u = c.codeUnitAt(0);
  return isDigit(c) || (u >= 65 && u <= 90) || (u >= 97 && u <= 122);
}
bool isSpace(String c) => c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\f' || c == '\v';

// 'x' - character constants
Tok charLit(int errLine, int errCol) {
  nextCh(); // skip opening quote
  int n = theCh.isEmpty ? 0 : theCh.codeUnitAt(0);
  if (theCh == '\'') {
    error(errLine, errCol, 'empty character constant');
  } else if (theCh == '\\') {
    nextCh();
    if (theCh == 'n') {
      n = 10;
    } else if (theCh == '\\') {
      n = 92;
    } else {
      error(errLine, errCol, 'unknown escape sequence \\$theCh');
    }
  }
  if (nextCh() != '\'') {
    error(errLine, errCol, 'multi-character constant');
  }
  nextCh();
  return Tok(tkInteger, errLine, errCol, n);
}

// process divide or comments
Tok divOrCmt(int errLine, int errCol) {
  if (nextCh() != '*') {
    return Tok(tkDiv, errLine, errCol);
  }
  // comment found
  nextCh();
  while (true) {
    if (theCh == '*') {
      if (nextCh() == '/') {
        nextCh();
        return gettok();
      }
    } else if (theCh.isEmpty) {
      error(errLine, errCol, 'EOF in comment');
    } else {
      nextCh();
    }
  }
}

// "string" (the text keeps its escapes, as the task output shows them)
Tok stringLit(String start, int errLine, int errCol) {
  var text = '';
  while (nextCh() != start) {
    if (theCh.isEmpty) error(errLine, errCol, 'EOF while scanning string literal');
    if (theCh == '\n') error(errLine, errCol, 'EOL while scanning string literal');
    if (theCh == '\\') {
      nextCh();
      if (theCh != 'n' && theCh != '\\') {
        error(errLine, errCol, 'escape sequence unknown \\$theCh');
      }
      text += '\\';
    }
    text += theCh;
  }
  nextCh();
  return Tok(tkString, errLine, errCol, text);
}

// handle identifiers and integers
Tok identOrInt(int errLine, int errCol) {
  var isNumber = true;
  var text = '';
  while (isAlnum(theCh) || theCh == '_') {
    text += theCh;
    if (!isDigit(theCh)) isNumber = false;
    nextCh();
  }
  if (text.isEmpty) {
    error(errLine, errCol, 'ident_or_int: unrecognized character: (${theCh.isEmpty ? 0 : theCh.codeUnitAt(0)}) \'$theCh\'');
  }
  if (isDigit(text[0])) {
    if (!isNumber) error(errLine, errCol, 'invalid number: $text');
    return Tok(tkInteger, errLine, errCol, int.parse(text));
  }
  if (keyWords.containsKey(text)) return Tok(keyWords[text]!, errLine, errCol);
  return Tok(tkIdent, errLine, errCol, text);
}

// look ahead for '>=', etc.
Tok follow(String expect, int ifyes, int ifno, int errLine, int errCol) {
  if (nextCh() == expect) {
    nextCh();
    return Tok(ifyes, errLine, errCol);
  }
  if (ifno == tkEOI) {
    error(errLine, errCol, 'follow: unrecognized character: (${theCh.isEmpty ? 0 : theCh.codeUnitAt(0)}) \'$theCh\'');
  }
  return Tok(ifno, errLine, errCol);
}

// return the next token
Tok gettok() {
  while (isSpace(theCh)) {
    nextCh();
  }
  final errLine = theLine;
  final errCol = theCol;
  if (theCh.isEmpty) return Tok(tkEOI, errLine, errCol);
  if (theCh == '/') return divOrCmt(errLine, errCol);
  if (theCh == '\'') return charLit(errLine, errCol);
  if (theCh == '<') return follow('=', tkLeq, tkLss, errLine, errCol);
  if (theCh == '>') return follow('=', tkGeq, tkGtr, errLine, errCol);
  if (theCh == '=') return follow('=', tkEq, tkAssign, errLine, errCol);
  if (theCh == '!') return follow('=', tkNeq, tkNot, errLine, errCol);
  if (theCh == '&') return follow('&', tkAnd, tkEOI, errLine, errCol);
  if (theCh == '|') return follow('|', tkOr, tkEOI, errLine, errCol);
  if (theCh == '"') return stringLit(theCh, errLine, errCol);
  if (symbols.containsKey(theCh)) {
    final sym = symbols[theCh]!;
    nextCh();
    return Tok(sym, errLine, errCol);
  }
  return identOrInt(errLine, errCol);
}

void main(List<String> args) {
  src = File(args.isNotEmpty ? args[0] : 'rsc/input.txt').readAsStringSync();
  while (true) {
    final t = gettok();
    var out = '${t.line.toString().padLeft(5)}  ${t.col.toString().padLeft(5)} ${allSyms[t.tok].padRight(14)}';
    if (t.tok == tkInteger || t.tok == tkIdent) {
      out += ' ${t.value}';
    } else if (t.tok == tkString) {
      out += ' "${t.value}"';
    }
    stdout.writeln(out);
    if (t.tok == tkEOI) break;
  }
}
