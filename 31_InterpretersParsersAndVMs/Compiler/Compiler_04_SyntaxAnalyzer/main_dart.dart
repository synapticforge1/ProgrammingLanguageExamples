// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
import 'dart:io';

const tkEOI = 0, tkMul = 1, tkDiv = 2, tkMod = 3, tkAdd = 4, tkSub = 5, tkNegate = 6, tkNot = 7, tkLss = 8,
    tkLeq = 9, tkGtr = 10, tkGeq = 11, tkEql = 12, tkNeq = 13, tkAssign = 14, tkAnd = 15, tkOr = 16, tkIf = 17,
    tkElse = 18, tkWhile = 19, tkPrint = 20, tkPutc = 21, tkLparen = 22, tkRparen = 23, tkLbrace = 24,
    tkRbrace = 25, tkSemi = 26, tkComma = 27, tkIdent = 28, tkInteger = 29, tkString = 30;

const ndIdent = 0, ndString = 1, ndInteger = 2, ndSequence = 3, ndIf = 4, ndPrtc = 5, ndPrts = 6, ndPrti = 7,
    ndWhile = 8, ndAssign = 9, ndNegate = 10, ndNot = 11;

const tokenNames = ['End_of_input', 'Op_multiply', 'Op_divide', 'Op_mod', 'Op_add', 'Op_subtract', 'Op_negate',
    'Op_not', 'Op_less', 'Op_lessequal', 'Op_greater', 'Op_greaterequal', 'Op_equal', 'Op_notequal', 'Op_assign',
    'Op_and', 'Op_or', 'Keyword_if', 'Keyword_else', 'Keyword_while', 'Keyword_print', 'Keyword_putc', 'LeftParen',
    'RightParen', 'LeftBrace', 'RightBrace', 'Semicolon', 'Comma', 'Identifier', 'Integer', 'String'];

const nodeNames = ['Identifier', 'String', 'Integer', 'Sequence', 'If', 'Prtc', 'Prts', 'Prti', 'While', 'Assign',
    'Negate', 'Not', 'Multiply', 'Divide', 'Mod', 'Add', 'Subtract', 'Less', 'LessEqual', 'Greater', 'GreaterEqual',
    'Equal', 'NotEqual', 'And', 'Or'];

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
const precedence = [-1, 13, 13, 13, 12, 12, 14, 14, 10, 10, 10, 10, 9, 9, -1, 5, 4,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1];
// node type made for each binary operator token
const binaryNode = [-1, 12, 13, 14, 15, 16, -1, -1, 17, 18, 19, 20, 21, 22, -1, 23, 24];

bool isBinary(int t) => precedence[t] >= 4 && precedence[t] <= 13;

class Token {
  final int tok, errLn, errCol;
  final String text;
  Token(this.tok, this.errLn, this.errCol, this.text);
}

class Tree {
  final int nodeType;
  final Tree? left, right;
  final String value;
  Tree(this.nodeType, this.left, this.right, this.value);
}

final tokens = <Token>[];
int pos = 0;
late Token token;

Never reportError(int line, int col, String msg) {
  stderr.writeln('($line, $col) error : $msg');
  exit(1);
}

void loadTokens(String text) {
  final re = RegExp(r'^\s*(\d+)\s+(\d+)\s+(\S+)\s*(.*)$');
  for (final raw in text.split('\n')) {
    final line = raw.trimRight();
    if (line.trim().isEmpty) continue;
    final m = re.firstMatch(line);
    if (m == null) reportError(0, 0, 'Bad line $line');
    final tok = tokenNames.indexOf(m.group(3)!);
    if (tok < 0) reportError(0, 0, 'Unknown token ${m.group(3)}');
    tokens.add(Token(tok, int.parse(m.group(1)!), int.parse(m.group(2)!), m.group(4)!));
  }
}

void getTok() {
  token = pos < tokens.length ? tokens[pos++] : Token(tkEOI, 0, 0, '');
}

Tree makeNode(int type, Tree? left, [Tree? right]) => Tree(type, left, right, '');
Tree makeLeaf(int type, String value) => Tree(type, null, null, value);

void expect(String msg, int s) {
  if (token.tok == s) {
    getTok();
    return;
  }
  reportError(token.errLn, token.errCol, "$msg: Expecting '${tokenNames[s]}', found '${tokenNames[token.tok]}'");
}

Tree? expr(int p) {
  Tree? x;
  switch (token.tok) {
    case tkLparen:
      x = parenExpr();
    case tkSub || tkAdd:
      final op = token.tok;
      getTok();
      final node = expr(precedence[tkNegate]);
      x = op == tkSub ? makeNode(ndNegate, node) : node;
    case tkNot:
      getTok();
      x = makeNode(ndNot, expr(precedence[tkNot]));
    case tkIdent:
      x = makeLeaf(ndIdent, token.text);
      getTok();
    case tkInteger:
      x = makeLeaf(ndInteger, token.text);
      getTok();
    default:
      reportError(token.errLn, token.errCol, 'Expecting a primary, found: ${tokenNames[token.tok]}');
  }
  while (isBinary(token.tok) && precedence[token.tok] >= p) {
    final op = token.tok;
    getTok();
    final node = expr(precedence[op] + 1);
    x = makeNode(binaryNode[op], x, node);
  }
  return x;
}

Tree? parenExpr() {
  expect('parenExpr', tkLparen);
  final t = expr(0);
  expect('parenExpr', tkRparen);
  return t;
}

Tree? stmt() {
  Tree? t;
  switch (token.tok) {
    case tkIf:
      getTok();
      final e = parenExpr();
      final s = stmt();
      Tree? s2;
      if (token.tok == tkElse) {
        getTok();
        s2 = stmt();
      }
      t = makeNode(ndIf, e, makeNode(ndIf, s, s2));
    case tkPutc:
      getTok();
      final e = parenExpr();
      t = makeNode(ndPrtc, e);
      expect('Putc', tkSemi);
    case tkPrint:
      getTok();
      expect('Print', tkLparen);
      while (true) {
        Tree e;
        if (token.tok == tkString) {
          e = makeNode(ndPrts, makeLeaf(ndString, token.text));
          getTok();
        } else {
          e = makeNode(ndPrti, expr(0));
        }
        t = makeNode(ndSequence, t, e);
        if (token.tok != tkComma) break;
        getTok();
      }
      expect('Print', tkRparen);
      expect('Print', tkSemi);
    case tkSemi:
      getTok();
    case tkIdent:
      final v = makeLeaf(ndIdent, token.text);
      getTok();
      expect('assign', tkAssign);
      final e = expr(0);
      t = makeNode(ndAssign, v, e);
      expect('assign', tkSemi);
    case tkWhile:
      getTok();
      final e = parenExpr();
      final s = stmt();
      t = makeNode(ndWhile, e, s);
    case tkLbrace:
      getTok();
      while (token.tok != tkRbrace && token.tok != tkEOI) {
        t = makeNode(ndSequence, t, stmt());
      }
      expect('Lbrace', tkRbrace);
    case tkEOI:
      break;
    default:
      reportError(token.errLn, token.errCol, "expecting start of statement, found '${tokenNames[token.tok]}'");
  }
  return t;
}

Tree? parse() {
  Tree? t;
  getTok();
  do {
    t = makeNode(ndSequence, t, stmt());
  } while (token.tok != tkEOI);
  return t;
}

void prtAst(Tree? t, StringBuffer out) {
  if (t == null) {
    out.write(';\n');
  } else if (t.nodeType == ndIdent || t.nodeType == ndInteger || t.nodeType == ndString) {
    out.write('${nodeNames[t.nodeType].padRight(14)}${t.value}\n');
  } else {
    out.write('${nodeNames[t.nodeType]}\n');
    prtAst(t.left, out);
    prtAst(t.right, out);
  }
}

void main(List<String> args) {
  final inName = args.isNotEmpty ? args[0] : 'rsc/input.txt';
  loadTokens(File(inName).readAsStringSync());
  final out = StringBuffer();
  prtAst(parse(), out);
  stdout.write(out);
}
