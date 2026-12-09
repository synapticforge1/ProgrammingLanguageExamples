// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
String flat(Object t) => t is List ? '(${t.map((e) => flat(e as Object)).join(', ')})' : '$t';

// A tuple prints "(", its elements one per line at one column further in, and ")".
String pprint(Object t, [int indent = 0]) {
  if (t is! List) return '$t';
  final sep = ',\n' + ' ' * (indent + 1);
  return '(' + t.map((e) => pprint(e as Object, indent + 1)).join(sep) + ')';
}

void main() {
  final trees = <Object>[
    [1, 2, 3, 4, 5, 6, 7, 8],
    [1, [[2, 3], [4, [5, [[6, 7], 8]]]]],
    [[[[1, 2], 3], 4], 5, 6, 7, 8],
  ];
  for (final tree in trees) {
    print("\nTree ${flat(tree)} can be pprint'd as:");
    print(pprint(tree));
  }
}
