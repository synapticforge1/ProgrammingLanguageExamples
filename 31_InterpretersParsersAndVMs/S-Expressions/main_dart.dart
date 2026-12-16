// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
final termRegex = RegExp(
    r'\s*(?:(\()|(\))|(-?\d+\.\d+|-?\d+)|("[^"]*")|([^(^)\s]+))');

// A parsed value is a List, a String, an int or a double.
Object parseSexp(String sexp) {
  final stack = <List<Object>>[];
  var out = <Object>[];
  for (final m in termRegex.allMatches(sexp)) {
    if (m.group(1) != null) {
      stack.add(out);
      out = <Object>[];
    } else if (m.group(2) != null) {
      if (stack.isEmpty) throw StateError('Trouble with nesting of brackets');
      final tmpout = out;
      out = stack.removeLast();
      out.add(tmpout);
    } else if (m.group(3) != null) {
      final v = double.parse(m.group(3)!);
      out.add(v == v.truncateToDouble() ? v.toInt() : v);
    } else if (m.group(4) != null) {
      final q = m.group(4)!;
      out.add(q.substring(1, q.length - 1));
    } else {
      out.add(m.group(5)!);
    }
  }
  if (stack.isNotEmpty) throw StateError('Trouble with nesting of brackets');
  return out[0];
}

// The parsed list as Python prints it: strings in single quotes, numbers bare.
String reprSexp(Object exp) {
  if (exp is List) return '[' + exp.map((x) => reprSexp(x as Object)).join(', ') + ']';
  if (exp is String) return "'$exp'";
  return '$exp';
}

String printSexp(Object exp) {
  if (exp is List) return '(' + exp.map((x) => printSexp(x as Object)).join(' ') + ')';
  if (exp is String && RegExp(r'[\s()]').hasMatch(exp)) return '"$exp"';
  return '$exp';
}

void main() {
  const sexp = ' ( ( data "quoted data" 123 4.5)\n'
      '         (data (123 (4.5) "(more" "data)")))';

  print("Input S-expression: '${sexp.replaceAll('\n', '\\n')}'");
  final parsed = parseSexp(sexp);
  print('\nParsed to Python: ${reprSexp(parsed)}');
  print("\nThen back to: '${printSexp(parsed)}'");
}
