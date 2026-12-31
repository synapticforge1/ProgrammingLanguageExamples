// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math';

int isqrt(int n) {
  int r = sqrt(n.toDouble()).floor();
  while (r * r > n) {
    r--;
  }
  while ((r + 1) * (r + 1) <= n) {
    r++;
  }
  return r;
}

/// The sorted triples (a <= b <= c) of sides 1..n with a*a + b*b + coeff*a*b == c*c, lowest first.
List<List<int>> triples(int n, int coeff) {
  final found = <List<int>>[];
  for (int a = 1; a <= n; a++) {
    for (int b = 1; b <= a; b++) {
      final c2 = a * a + b * b + coeff * a * b;
      final c = isqrt(c2);
      if (c <= n && c * c == c2) {
        found.add([a, b, c]..sort());
      }
    }
  }
  found.sort((x, y) {
    for (int i = 0; i < 3; i++) {
      if (x[i] != y[i]) return x[i] - y[i];
    }
    return 0;
  });
  return found;
}

void main() {
  print('Integer triangular triples for sides 1..13:');
  final angles = [90, 60, 120];
  final coeffs = [0, -1, 1];
  for (int i = 0; i < 3; i++) {
    final t = triples(13, coeffs[i]);
    print('  ${angles[i].toString().padLeft(3)} degrees has ${t.length} solutions:');
    print('    [${t.map((x) => '(${x[0]}, ${x[1]}, ${x[2]})').join(', ')}]');
  }
  final t60 = triples(10000, -1);
  print('Extra credit: ${t60.where((x) => x[0] != x[1] || x[1] != x[2]).length}');
}
