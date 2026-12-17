// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has list comprehensions as collection-for (Triples1); Triples2 uses expand (bind) and Triples3 filters a product.
typedef Triple = (int, int, int);

void show(String label, List<Triple> ts) =>
    print('$label: [${ts.map((t) => '(${t.$1}, ${t.$2}, ${t.$3})').join(', ')}]');

void main() {
  const n = 20;

  final t1 = <Triple>[
    for (var x = 1; x <= n; x++)
      for (var y = x; y <= n; y++)
        for (var z = y; z <= n; z++)
          if (x * x + y * y == z * z) (x, y, z),
  ];
  show('Triples1', t1);

  final t2 = List.generate(n, (i) => i + 1).expand((x) =>
      List.generate(n - x + 1, (i) => x + i).expand((y) =>
          List.generate(n - y + 1, (i) => y + i)
              .where((z) => x * x + y * y == z * z)
              .map((z) => (x, y, z)))).toList();
  show('Triples2', t2);

  final t3 = <Triple>[
    for (var x = 1; x <= n; x++)
      for (var y = 1; y <= n; y++)
        for (var z = 1; z <= n; z++) (x, y, z),
  ].where((t) => t.$1 * t.$1 + t.$2 * t.$2 == t.$3 * t.$3 && t.$1 <= t.$2 && t.$2 <= t.$3).toList();
  show('Triples3', t3);
}
