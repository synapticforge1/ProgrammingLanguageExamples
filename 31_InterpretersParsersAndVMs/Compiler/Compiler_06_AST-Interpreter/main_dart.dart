// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

const int ndIdent = 0, ndString = 1, ndInteger = 2, ndSequence = 3, ndIf = 4, ndPrtc = 5, ndPrts = 6,
    ndPrti = 7, ndWhile = 8, ndAssign = 9, ndNegate = 10, ndNot = 11, ndMul = 12, ndDiv = 13,
    ndMod = 14, ndAdd = 15, ndSub = 16, ndLss = 17, ndLeq = 18, ndGtr = 19, ndGeq = 20,
    ndEql = 21, ndNeq = 22, ndAnd = 23, ndOr = 24;

// Ordered like the node type numbers above
const List<String> names = [
  "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While",
  "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual",
  "Greater", "GreaterEqual", "Equal", "NotEqual", "And", "Or",
];

class Tree {
  final int nodeType;
  final Tree? left;
  final Tree? right;
  final int value;
  Tree(this.nodeType, this.left, this.right, this.value);
}

final List<String> stringPool = [];
final List<String> globalNames = [];
final List<int> globalValues = [];
List<String> lines = [];
int lineNo = 0;
final StringBuffer out = StringBuffer();

Never error(String msg) {
  stdout.write(out.toString());
  stdout.write('error: $msg\n');
  exit(1);
}

Tree makeNode(int nodeType, Tree? left, Tree? right) => Tree(nodeType, left, right, 0);

Tree makeLeaf(int nodeType, int value) => Tree(nodeType, null, null, value);

int b2i(bool b) => b ? 1 : 0;

int interp(Tree? x) {
  /* interpret the parse tree */
  if (x == null) return 0;
  switch (x.nodeType) {
    case ndInteger: return x.value;
    case ndIdent: return globalValues[x.value];
    case ndString: return x.value;

    case ndAssign: return globalValues[x.left!.value] = interp(x.right);
    case ndAdd: return interp(x.left) + interp(x.right);
    case ndSub: return interp(x.left) - interp(x.right);
    case ndMul: return interp(x.left) * interp(x.right);
    case ndDiv: return interp(x.left) ~/ interp(x.right);
    case ndMod: return interp(x.left).remainder(interp(x.right));
    case ndLss: return b2i(interp(x.left) < interp(x.right));
    case ndGtr: return b2i(interp(x.left) > interp(x.right));
    case ndLeq: return b2i(interp(x.left) <= interp(x.right));
    case ndGeq: return b2i(interp(x.left) >= interp(x.right));
    case ndEql: return b2i(interp(x.left) == interp(x.right));
    case ndNeq: return b2i(interp(x.left) != interp(x.right));
    case ndAnd: return b2i(interp(x.left) != 0 && interp(x.right) != 0);
    case ndOr: return b2i(interp(x.left) != 0 || interp(x.right) != 0);
    case ndNegate: return -interp(x.left);
    case ndNot: return b2i(interp(x.left) == 0);

    case ndIf:
      if (interp(x.left) != 0) {
        interp(x.right!.left);
      } else {
        interp(x.right!.right);
      }
      return 0;

    case ndWhile:
      while (interp(x.left) != 0) {
        interp(x.right);
      }
      return 0;

    case ndPrtc:
      out.writeCharCode(interp(x.left));
      return 0;
    case ndPrti:
      out.write(interp(x.left));
      return 0;
    case ndPrts:
      out.write(stringPool[interp(x.left)]);
      return 0;

    case ndSequence:
      interp(x.left);
      interp(x.right);
      return 0;

    default:
      error('interp: unknown tree type ${x.nodeType}');
  }
}

int getEnumValue(String name) {
  final i = names.indexOf(name);
  if (i < 0) error('Unknown token $name');
  return i;
}

int fetchStringOffset(String st) {
  final s = st
      .substring(1, st.length - 1)
      .replaceAllMapped(RegExp(r'\\(n|\\)'), (m) => m[1] == 'n' ? '\n' : '\\');
  var i = stringPool.indexOf(s);
  if (i < 0) {
    stringPool.add(s);
    i = stringPool.length - 1;
  }
  return i;
}

int fetchVarOffset(String name) {
  var i = globalNames.indexOf(name);
  if (i < 0) {
    globalNames.add(name);
    globalValues.add(0);
    i = globalNames.length - 1;
  }
  return i;
}

Tree? loadAst() {
  if (lineNo >= lines.length) return null;
  final yytext = lines[lineNo++].trimRight();

  // get first token
  final tok = yytext.split(' ')[0];
  if (tok[0] == ';') return null;
  final nodeType = getEnumValue(tok);

  // if there is extra data, get it
  final p = yytext.substring(tok.length).trim();
  if (p.isNotEmpty) {
    int n = 0;
    switch (nodeType) {
      case ndIdent: n = fetchVarOffset(p); break;
      case ndInteger: n = int.parse(p); break;
      case ndString: n = fetchStringOffset(p); break;
      default: error('Unknown node type: $p');
    }
    return makeLeaf(nodeType, n);
  }

  final left = loadAst();
  final right = loadAst();
  return makeNode(nodeType, left, right);
}

void main(List<String> args) {
  final fn = args.isNotEmpty ? args[0] : 'rsc/input.txt';
  try {
    lines = File(fn).readAsLinesSync();
  } catch (e) {
    error("Can't open $fn");
  }
  interp(loadAst());
  stdout.write(out.toString());
}
