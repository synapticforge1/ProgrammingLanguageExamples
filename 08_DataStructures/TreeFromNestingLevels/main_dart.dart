// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format().

// Python's to_tree: returns the index reached and the list built.
(int, List<Object>) toTree(List<int> x, int index, int depth) {
  final soFar = <Object>[];
  while (index < x.length) {
    final thisOne = x[index];
    if (thisOne == depth) {
      soFar.add(thisOne);
    } else if (thisOne > depth) {
      final (i, deeper) = toTree(x, index, depth + 1);
      index = i;
      soFar.add(deeper);
    } else {
      index -= 1;
      break;
    }
    index += 1;
  }
  return (index, soFar);
}

String repr(Object n) =>
    n is int ? '$n' : '[${(n as List<Object>).map(repr).join(', ')}]';

// pprint's _format with width 9
String format(Object n, int indent, int allow) {
  final r = repr(n);
  if (n is int || (n as List<Object>).isEmpty || r.length <= 9 - indent - allow) {
    return r;
  }
  final items = <String>[];
  for (var i = 0; i < n.length; i++) {
    items.add(format(n[i], indent + 1, i == n.length - 1 ? allow + 1 : 1));
  }
  return '[${items.join(',\n${' ' * (indent + 1)}')}]';
}

void main() {
  final exercises = <List<int>>[
    [],
    [1, 2, 4],
    [3, 1, 3, 1],
    [1, 2, 3, 1],
    [3, 2, 1, 3],
    [3, 3, 3, 1, 1, 3, 3, 3],
  ];
  for (final flat in exercises) {
    final (_, nest) = toTree(flat, 0, 1);
    print('${repr(flat)} NESTS TO: ${repr(nest)}');
    print(' OR ${format(nest, 0, 0).replaceAll('\n', '\n    ')}\n');
  }
}
