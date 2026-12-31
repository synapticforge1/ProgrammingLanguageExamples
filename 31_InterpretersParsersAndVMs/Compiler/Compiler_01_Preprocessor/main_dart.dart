// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
import 'dart:io';

const int maxIncludeDepth = 5;
final Map<String, String> constants = {};
final Map<String, List<String>> macroParams = {};
final Map<String, String> macroExpr = {};
final StringBuffer out = StringBuffer();

bool isWord(String c) {
  int u = c.codeUnitAt(0);
  return (u >= 97 && u <= 122) || (u >= 65 && u <= 90) || (u >= 48 && u <= 57) || u == 95;
}

bool isIdentStart(String c) {
  int u = c.codeUnitAt(0);
  return (u >= 97 && u <= 122) || (u >= 65 && u <= 90) || u == 95;
}

bool isParamChar(String c) => isWord(c) || c == '.' || c == ',' || c == ' ' || c == '\t';

Never fail(String message) {
  stderr.writeln(message);
  exit(1);
}

// #include "file" -> file name, or null
String? matchInclude(String line) {
  if (!line.startsWith('#include')) return null;
  int i = 8;
  if (i >= line.length || (line[i] != ' ' && line[i] != '\t')) return null;
  while (i < line.length && (line[i] == ' ' || line[i] == '\t')) {
    i++;
  }
  if (i >= line.length || line[i] != '"') return null;
  i++;
  int b = i;
  if (i >= line.length || !isIdentStart(line[i])) return null;
  while (i < line.length && (isWord(line[i]) || line[i] == '.' || line[i] == '/')) {
    i++;
  }
  if (i >= line.length || line[i] != '"') return null;
  String name = line.substring(b, i);
  i++;
  while (i < line.length && (line[i] == ' ' || line[i] == '\t')) {
    i++;
  }
  return i == line.length ? name : null;
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR -> [name, params or null, expr], or null
List<String?>? matchDefine(String line) {
  if (!line.startsWith('#define')) return null;
  int i = 7, n = line.length;
  if (i >= n || (line[i] != ' ' && line[i] != '\t')) return null;
  while (i < n && (line[i] == ' ' || line[i] == '\t')) {
    i++;
  }
  if (i >= n || !isIdentStart(line[i])) return null;
  int b = i;
  while (i < n && isWord(line[i])) {
    i++;
  }
  String name = line.substring(b, i);
  String? params;
  if (i < n && line[i] == '(') {
    i++;
    int pb = i;
    while (i < n && isParamChar(line[i])) {
      i++;
    }
    if (i >= n || line[i] != ')') return null;
    params = line.substring(pb, i);
    i++;
  }
  if (i >= n || line[i] != ' ') return null;
  while (i < n && line[i] == ' ') {
    i++;
  }
  return [name, params, line.substring(i)];
}

List<String> parseParameters(String params) => params.split(',').map((p) => p.trim()).toList();

// Replaces whole words by f(word), or keeps the word when f gives null.
String mapWords(String text, String? Function(String) f) {
  StringBuffer res = StringBuffer();
  int i = 0;
  while (i < text.length) {
    if (isWord(text[i])) {
      int j = i;
      while (j < text.length && isWord(text[j])) {
        j++;
      }
      String w = text.substring(i, j);
      res.write(f(w) ?? w);
      i = j;
    } else {
      res.write(text[i]);
      i++;
    }
  }
  return res.toString();
}

String expandCall(String name, String paramText, String original) {
  List<String> args = parseParameters(paramText);
  List<String>? params = macroParams[name];
  if (params == null || args.length != params.length) return original;
  String body = mapWords(macroExpr[name]!, (w) {
    int k = params.lastIndexOf(w);
    return k >= 0 ? args[k] : null;
  });
  return mapWords(body, (w) => constants[w]);
}

String expandLiteral(String text) {
  StringBuffer res = StringBuffer();
  int n = text.length;
  int i = 0;
  while (i < n) {
    if (text[i] == '#') {
      int j = i + 1;
      if (j < n && isIdentStart(text[j])) {
        while (j < n && isWord(text[j])) {
          j++;
        }
        String name = text.substring(i + 1, j);
        if (j < n && text[j] == '(') {
          j++;
          int b = j;
          while (j < n && isParamChar(text[j])) {
            j++;
          }
          if (j + 1 < n && text[j] == ')' && text[j + 1] == '#') {
            res.write(expandCall(name, text.substring(b, j), text.substring(i, j + 2)));
            i = j + 2;
            continue;
          }
        }
      }
      res.write('#');
      i++;
    } else {
      res.write(text[i]);
      i++;
    }
  }
  return res.toString();
}

void preprocess(String source, int depth) {
  List<String> lines = source.split('\n');
  bool endsWithNewline = source.endsWith('\n');
  if (lines.last.isEmpty) lines.removeLast();
  for (int n = 0; n < lines.length; n++) {
    String line = lines[n];
    String? inc = matchInclude(line);
    if (inc != null) {
      if (depth + 1 > maxIncludeDepth) fail('maximum include depth reached');
      preprocess(File(inc).readAsStringSync(), depth + 1);
      continue;
    }
    List<String?>? def = matchDefine(line);
    if (def != null) {
      String name = def[0]!;
      if (def[1] == null) {
        if (constants.containsKey(name)) fail("illegal constant redefinition '$name'");
        constants[name] = def[2]!;
      } else {
        if (macroParams.containsKey(name)) fail("illegal macro redefinition '$name'");
        macroParams[name] = parseParameters(def[1]!);
        macroExpr[name] = def[2]!;
      }
      continue;
    }
    out.write(expandLiteral(line));
    if (n < lines.length - 1 || endsWithNewline) out.write('\n');
  }
}

void main(List<String> args) {
  String infile = args.isNotEmpty ? args[0] : 'rsc/input.txt';
  preprocess(File(infile).readAsStringSync(), 0);
  stdout.write(out.toString());
}
