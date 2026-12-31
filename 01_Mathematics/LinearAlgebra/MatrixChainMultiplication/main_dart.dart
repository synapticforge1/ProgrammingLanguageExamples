// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
List<String> aux(int n, int k) {
  final r = <String>[];
  if (n == 1) {
    r.add('$k');
  } else if (n == 2) {
    r.add('[$k, ${k + 1}]');
  } else {
    for (var i = 1; i < n; i++) {
      for (final u in aux(i, k)) {
        for (final v in aux(n - i, k + i)) {
          r.add('[$u, $v]');
        }
      }
    }
  }
  return r;
}

// Dynamic programme of main_py.py's optim4: m = costs, s = split points; the first cheapest split wins.
String order(List<List<int>> s, int i, int j) {
  if (i == j) return String.fromCharCode(i + 65);
  return '(${order(s, i, s[i][j])}${order(s, s[i][j] + 1, j)})';
}

void main() {
  for (final u in aux(4, 0)) {
    print(u);
  }
  print('');
  final lists = [
    [5, 6, 3, 1],
    [1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2],
    [1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10],
  ];
  for (final dims in lists) {
    final n = dims.length - 1;
    final m = List.generate(n, (_) => List.filled(n, 0));
    final s = List.generate(n, (_) => List.filled(n, 0));
    for (var len = 1; len < n; len++) {
      for (var i = 0; i < n - len; i++) {
        final j = i + len;
        m[i][j] = 2147483647;
        for (var k = i; k < j; k++) {
          final cost = m[i][k] + m[k + 1][j] + dims[i] * dims[k + 1] * dims[j + 1];
          if (cost < m[i][j]) {
            m[i][j] = cost;
            s[i][j] = k;
          }
        }
      }
    }
    print('Dims  : $dims');
    print('Order : ${order(s, 0, n - 1)}');
    print('Cost  : ${m[0][n - 1]}');
    print('');
  }
}
