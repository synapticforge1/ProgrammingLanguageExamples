// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from the first argument when given, otherwise rsc/input.txt; an exception replaces C's longjmp.
import 'dart:io';

class Failed implements Exception {}

String src = ''; // the statement being checked
int pos = 0; // current position in it

int ch(int i) => i < src.length ? src.codeUnitAt(i) : 0;
bool isSpace(int c) => c == 32 || (c >= 9 && c <= 13);
bool isDigit(int c) => c >= 48 && c <= 57;
bool isAlpha(int c) => (c >= 97 && c <= 122) || (c >= 65 && c <= 90);
bool isAlnum(int c) => isDigit(c) || isAlpha(c);

bool at(String c) {
  if (ch(pos) == c.codeUnitAt(0)) {
    pos++;
    return true;
  }
  return false;
}

bool test(String s) =>
    src.startsWith(s, pos) && !isAlnum(ch(pos + s.length)) && ch(pos + s.length) != 95;

bool isWord(String s) {
  if (test(s)) {
    pos += s.length;
    return true;
  }
  return false;
}

Never error(String message) {
  stdout.write('false  $src\n${' ' * (pos + 7)}^ $message\n');
  throw Failed();
}

void skipSpace() {
  while (isSpace(ch(pos))) {
    pos++;
  }
}

void expr(int level) {
  skipSpace();
  if (at('(')) {
    expr(0);
    if (!at(')')) error('missing close paren');
  } else if (level <= 4 && isWord('not')) {
    expr(6);
  } else if (test('or') || test('and') || test('not')) {
    error('expected a primary, found an operator');
  } else if (isDigit(ch(pos))) {
    while (isDigit(ch(pos))) {
      pos++;
    }
  } else if (isAlpha(ch(pos))) {
    while (isAlnum(ch(pos)) || ch(pos) == 95) {
      pos++;
    }
  } else {
    error('expected a primary');
  }

  while (true) {
    // then look for zero or more valid following operators
    skipSpace();
    if (level <= 2 && isWord('or')) {
      expr(3);
    } else if (level <= 3 && isWord('and')) {
      expr(4);
    } else if (level <= 4 && (at('=') || at('<'))) {
      expr(5);
    } else if (level == 5 && (ch(pos) == 61 || ch(pos) == 60)) {
      error('non-associative');
    } else if (level <= 6 && (at('+') || at('-'))) {
      expr(7);
    } else if (level <= 7 && (at('*') || at('/'))) {
      expr(8);
    } else {
      break;
    }
  }
}

void parse(String source) {
  src = source;
  pos = 0;
  try {
    expr(0);
    if (pos < src.length) error('unexpected character following valid parse');
    stdout.write(' true  $src\n');
  } on Failed {
    // the error was already reported
  }
}

void main(List<String> args) {
  final path = args.isNotEmpty ? args[0] : 'rsc/input.txt';
  for (final raw in File(path).readAsStringSync().split('\n')) {
    final line = raw.endsWith('\r') ? raw.substring(0, raw.length - 1) : raw;
    if (line.isNotEmpty) parse(line);
  }
}
