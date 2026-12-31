// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

const ndIdent = 0, ndString = 1, ndInteger = 2, ndSequence = 3, ndIf = 4, ndPrtc = 5, ndPrts = 6,
    ndPrti = 7, ndWhile = 8, ndAssign = 9, ndNegate = 10, ndNot = 11, ndMul = 12, ndDiv = 13,
    ndMod = 14, ndAdd = 15, ndSub = 16, ndLss = 17, ndLeq = 18, ndGtr = 19, ndGeq = 20,
    ndEql = 21, ndNeq = 22, ndAnd = 23, ndOr = 24;

const fetch = 0, store = 1, push = 2, add = 3, sub = 4, mul = 5, div = 6, mod = 7, lt = 8, gt = 9,
    le = 10, ge = 11, eq = 12, ne = 13, and = 14, or = 15, neg = 16, not = 17, jmp = 18, jz = 19,
    prtc = 20, prts = 21, prti = 22, halt = 23;

const allSyms = {
  'Identifier': ndIdent, 'String': ndString, 'Integer': ndInteger, 'Sequence': ndSequence,
  'If': ndIf, 'Prtc': ndPrtc, 'Prts': ndPrts, 'Prti': ndPrti, 'While': ndWhile,
  'Assign': ndAssign, 'Negate': ndNegate, 'Not': ndNot, 'Multiply': ndMul, 'Divide': ndDiv,
  'Mod': ndMod, 'Add': ndAdd, 'Subtract': ndSub, 'Less': ndLss, 'LessEqual': ndLeq,
  'Greater': ndGtr, 'GreaterEqual': ndGeq, 'Equal': ndEql, 'NotEqual': ndNeq, 'And': ndAnd,
  'Or': ndOr,
};

const operators = {
  ndLss: lt, ndGtr: gt, ndLeq: le, ndGeq: ge, ndEql: eq, ndNeq: ne, ndAnd: and, ndOr: or,
  ndSub: sub, ndAdd: add, ndDiv: div, ndMul: mul, ndMod: mod,
};

const unaryOperators = {ndNegate: neg, ndNot: not};

const opNames = ['fetch', 'store', 'push', 'add', 'sub', 'mul', 'div', 'mod', 'lt', 'gt', 'le',
    'ge', 'eq', 'ne', 'and', 'or', 'neg', 'not', 'jmp', 'jz', 'prtc', 'prts', 'prti', 'halt'];

class Node {
  int nodeType;
  Node? left, right;
  String value;
  Node(this.nodeType, {this.left, this.right, this.value = ''});
}

List<int> code = [];
List<String> stringPool = [];
List<String> globals = [];
late List<String> inputLines;
int inputPos = 0;

void error(String msg) {
  print(msg);
  exit(1);
}

void emitByte(int x) => code.add(x);

void emitWord(int x) {
  for (var i = 0; i < 4; i++) {
    code.add((x >> (8 * i)) & 0xff);
  }
}

void emitWordAt(int at, int n) {
  for (var i = 0; i < 4; i++) {
    code[at + i] = (n >> (8 * i)) & 0xff;
  }
}

int bytesToInt(int at) {
  var v = 0;
  for (var i = 0; i < 4; i++) {
    v |= code[at + i] << (8 * i);
  }
  return v.toSigned(32);
}

int hole() {
  var t = code.length;
  emitWord(0);
  return t;
}

int fetchVarOffset(String name) {
  var n = globals.indexOf(name);
  if (n < 0) {
    globals.add(name);
    n = globals.length - 1;
  }
  return n;
}

int fetchStringOffset(String s) {
  var n = stringPool.indexOf(s);
  if (n < 0) {
    stringPool.add(s);
    n = stringPool.length - 1;
  }
  return n;
}

void codeGen(Node? x) {
  if (x == null) return;
  switch (x.nodeType) {
    case ndIdent:
      emitByte(fetch);
      emitWord(fetchVarOffset(x.value));
    case ndInteger:
      emitByte(push);
      emitWord(int.parse(x.value));
    case ndString:
      emitByte(push);
      emitWord(fetchStringOffset(x.value));
    case ndAssign:
      var n = fetchVarOffset(x.left!.value);
      codeGen(x.right);
      emitByte(store);
      emitWord(n);
    case ndIf:
      codeGen(x.left); // expr
      emitByte(jz); // if false, jump
      var p1 = hole(); // make room for jump dest
      codeGen(x.right!.left); // if true statements
      var p2 = 0;
      if (x.right!.right != null) {
        emitByte(jmp); // jump over else statements
        p2 = hole();
      }
      emitWordAt(p1, code.length - p1);
      if (x.right!.right != null) {
        codeGen(x.right!.right); // else statements
        emitWordAt(p2, code.length - p2);
      }
    case ndWhile:
      var p1 = code.length;
      codeGen(x.left);
      emitByte(jz);
      var p2 = hole();
      codeGen(x.right);
      emitByte(jmp); // jump back to the top
      emitWord(p1 - code.length);
      emitWordAt(p2, code.length - p2);
    case ndSequence:
      codeGen(x.left);
      codeGen(x.right);
    case ndPrtc:
      codeGen(x.left);
      emitByte(prtc);
    case ndPrti:
      codeGen(x.left);
      emitByte(prti);
    case ndPrts:
      codeGen(x.left);
      emitByte(prts);
    default:
      if (operators.containsKey(x.nodeType)) {
        codeGen(x.left);
        codeGen(x.right);
        emitByte(operators[x.nodeType]!);
      } else if (unaryOperators.containsKey(x.nodeType)) {
        codeGen(x.left);
        emitByte(unaryOperators[x.nodeType]!);
      } else {
        error('error in code generator - found ${x.nodeType}, expecting operator');
      }
  }
}

void listCode() {
  var out = StringBuffer();
  out.writeln('Datasize: ${globals.length} Strings: ${stringPool.length}');
  for (var s in stringPool) {
    out.writeln(s);
  }
  var pc = 0;
  while (pc < code.length) {
    out.write('${pc.toString().padLeft(4)} ');
    var op = code[pc++];
    if (op == fetch || op == store) {
      out.writeln('${opNames[op]} [${bytesToInt(pc)}]');
      pc += 4;
    } else if (op == push) {
      out.writeln('push  ${bytesToInt(pc)}');
      pc += 4;
    } else if (op == jmp) {
      out.writeln('jmp    (${bytesToInt(pc)}) ${pc + bytesToInt(pc)}');
      pc += 4;
    } else if (op == jz) {
      out.writeln('jz     (${bytesToInt(pc)}) ${pc + bytesToInt(pc)}');
      pc += 4;
    } else if (op >= add && op <= halt) {
      out.writeln(opNames[op]);
    } else {
      error('list_code: Unknown opcode $op');
    }
  }
  stdout.write(out);
}

Node? loadAst() {
  var line = inputPos < inputLines.length ? inputLines[inputPos++].trimRight() : '';
  var sp = line.indexOf(' ');
  var text = sp < 0 ? line : line.substring(0, sp);
  if (text == ';') return null;
  var nodeType = allSyms[text];
  if (nodeType == null) error('Unknown token $text');
  if (sp >= 0) {
    return Node(nodeType!, value: line.substring(sp).trimLeft());
  }
  var left = loadAst();
  var right = loadAst();
  return Node(nodeType!, left: left, right: right);
}

void main(List<String> args) {
  var fn = args.isNotEmpty ? args[0] : 'rsc/input.txt';
  try {
    inputLines = File(fn).readAsLinesSync();
  } on FileSystemException {
    error("Can't open $fn");
  }
  var n = loadAst();
  codeGen(n);
  emitByte(halt);
  listCode();
}
