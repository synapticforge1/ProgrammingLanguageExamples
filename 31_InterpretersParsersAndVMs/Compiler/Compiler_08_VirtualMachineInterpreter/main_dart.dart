// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): a backslash before any character but n or another backslash is kept (the program hung on it).
import 'dart:io';

const int FETCH = 0, STORE = 1, PUSH = 2, ADD = 3, SUB = 4, MUL = 5, DIV = 6, MOD = 7, LT = 8, GT = 9,
    LE = 10, GE = 11, EQ = 12, NE = 13, AND = 14, OR = 15, NEG = 16, NOT = 17, JMP = 18, JZ = 19,
    PRTC = 20, PRTS = 21, PRTI = 22, HALT = 23;

const Map<String, int> codeMap = {
  'fetch': FETCH, 'store': STORE, 'push': PUSH, 'add': ADD, 'sub': SUB, 'mul': MUL, 'div': DIV,
  'mod': MOD, 'lt': LT, 'gt': GT, 'le': LE, 'ge': GE, 'eq': EQ, 'ne': NE, 'and': AND, 'or': OR,
  'not': NOT, 'neg': NEG, 'jmp': JMP, 'jz': JZ, 'prtc': PRTC, 'prts': PRTS, 'prti': PRTI, 'halt': HALT,
};

final List<int> code = [];
final List<String> stringPool = [];
const int wordSize = 4;
final StringBuffer out = StringBuffer();

Never error(String msg) {
  print(msg);
  exit(1);
}

void emitByte(int x) => code.add(x);

void emitWord(int x) {
  for (int i = 0; i < 4; i++) {
    code.add((x >> (8 * i)) & 0xff);
  }
}

int bytesToInt(int pc) {
  int v = code[pc] | (code[pc + 1] << 8) | (code[pc + 2] << 16) | (code[pc + 3] << 24);
  return v.toSigned(32);
}

void runVM(int dataSize) {
  final List<int> stack = List<int>.filled(dataSize + 1, 0, growable: true);
  int pc = 0;
  while (true) {
    final int op = code[pc];
    pc += 1;
    final int n = stack.length;
    switch (op) {
      case FETCH: stack.add(stack[bytesToInt(pc)]); pc += wordSize; break;
      case STORE: stack[bytesToInt(pc)] = stack.removeLast(); pc += wordSize; break;
      case PUSH: stack.add(bytesToInt(pc)); pc += wordSize; break;
      case ADD: stack[n - 2] = (stack[n - 2] + stack[n - 1]).toSigned(32); stack.removeLast(); break;
      case SUB: stack[n - 2] = (stack[n - 2] - stack[n - 1]).toSigned(32); stack.removeLast(); break;
      case MUL: stack[n - 2] = (stack[n - 2] * stack[n - 1]).toSigned(32); stack.removeLast(); break;
      // use C like division semantics
      case DIV: stack[n - 2] = stack[n - 2] ~/ stack[n - 1]; stack.removeLast(); break;
      case MOD: stack[n - 2] = stack[n - 2].remainder(stack[n - 1]); stack.removeLast(); break;
      case LT: stack[n - 2] = stack[n - 2] < stack[n - 1] ? 1 : 0; stack.removeLast(); break;
      case GT: stack[n - 2] = stack[n - 2] > stack[n - 1] ? 1 : 0; stack.removeLast(); break;
      case LE: stack[n - 2] = stack[n - 2] <= stack[n - 1] ? 1 : 0; stack.removeLast(); break;
      case GE: stack[n - 2] = stack[n - 2] >= stack[n - 1] ? 1 : 0; stack.removeLast(); break;
      case EQ: stack[n - 2] = stack[n - 2] == stack[n - 1] ? 1 : 0; stack.removeLast(); break;
      case NE: stack[n - 2] = stack[n - 2] != stack[n - 1] ? 1 : 0; stack.removeLast(); break;
      case AND: stack[n - 2] = (stack[n - 2] != 0 && stack[n - 1] != 0) ? 1 : 0; stack.removeLast(); break;
      case OR: stack[n - 2] = (stack[n - 2] != 0 || stack[n - 1] != 0) ? 1 : 0; stack.removeLast(); break;
      case NEG: stack[n - 1] = -stack[n - 1]; break;
      case NOT: stack[n - 1] = stack[n - 1] == 0 ? 1 : 0; break;
      case JMP: pc += bytesToInt(pc); break;
      case JZ:
        if (stack.removeLast() != 0) {
          pc += wordSize;
        } else {
          pc += bytesToInt(pc);
        }
        break;
      case PRTC: out.writeCharCode(stack.removeLast()); break;
      case PRTS: out.write(stringPool[stack.removeLast()]); break;
      case PRTI: out.write(stack.removeLast()); break;
      case HALT: return;
    }
  }
}

String strTrans(String srce) {
  final StringBuffer dest = StringBuffer();
  int i = 0;
  while (i < srce.length) {
    if (srce[i] == '\\' && i + 1 < srce.length) {
      if (srce[i + 1] == 'n') {
        dest.write('\n');
        i += 2;
      } else if (srce[i + 1] == '\\') {
        dest.write('\\');
        i += 2;
      } else {
        dest.write(srce[i]);
        i += 1;
      }
    } else {
      dest.write(srce[i]);
      i += 1;
    }
  }
  return dest.toString();
}

int loadCode(String text) {
  final List<String> lines = text.split('\n');
  int ln = 0;
  final String first = lines[ln++];
  if (first.isEmpty) {
    error('empty line');
  }
  final List<String> lineList = first.trim().split(RegExp(r'\s+'));
  final int dataSize = int.parse(lineList[1]);
  final int nStrings = int.parse(lineList[3]);

  for (int i = 0; i < nStrings; i++) {
    stringPool.add(strTrans(lines[ln++].trim().replaceAll(RegExp(r'^"+|"+$'), '')));
  }

  for (; ln < lines.length; ln++) {
    final List<String> parts = lines[ln].trim().split(RegExp(r'\s+'));
    if (parts[0].isEmpty) continue;
    final int offset = int.parse(parts[0]);
    final String instr = parts[1];
    final int? opcode = codeMap[instr];
    if (opcode == null) {
      error('Unknown instruction $instr at $offset');
    }
    emitByte(opcode);
    if (opcode == JMP || opcode == JZ) {
      final int p = int.parse(parts[3]);
      emitWord(p - (offset + 1));
    } else if (opcode == PUSH) {
      emitWord(int.parse(parts[2]));
    } else if (opcode == FETCH || opcode == STORE) {
      emitWord(int.parse(parts[2].replaceAll(RegExp(r'^\[|\]$'), '')));
    }
  }
  return dataSize;
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'rsc/input.txt';
  String text;
  try {
    text = File(name).readAsStringSync();
  } on FileSystemException {
    error("Can't open $name");
  }
  final int dataSize = loadCode(text);
  runVM(dataSize);
  stdout.write(out.toString());
}
