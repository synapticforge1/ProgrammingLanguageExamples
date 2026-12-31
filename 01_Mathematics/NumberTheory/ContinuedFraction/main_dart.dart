// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the RC code used doubles (17 digits); the shared output has 50 decimals, so the fraction is held exactly as P/Q
// (the backward loop temp = b / (a + temp) becomes P, Q = b*Q, a*Q + P with BigInt) and the 50 digits come from one long division, rounded half to even.
String calc(List<int> Function(int) f, int n) {
  var p = BigInt.zero;
  var q = BigInt.one;
  for (var ni = n; ni >= 1; ni--) {
    final c = f(ni);
    final np = BigInt.from(c[1]) * q;
    q = BigInt.from(c[0]) * q + p;
    p = np;
  }
  final r = BigInt.from(f(0)[0]) * q + p;
  final num = r * BigInt.from(10).pow(50);
  var quo = num ~/ q;
  final rem = num - quo * q;
  final cmp = (rem * BigInt.two).compareTo(q);
  if (cmp > 0 || (cmp == 0 && quo.isOdd)) quo += BigInt.one;
  final s = quo.toString().padLeft(51, '0');
  return '${s.substring(0, s.length - 50)}.${s.substring(s.length - 50)}';
}

void main() {
  final fs = <List<int> Function(int)>[
    (n) => [n > 0 ? 2 : 1, 1],
    (n) => [n > 0 ? n : 2, n > 1 ? n - 1 : 1],
    (n) => [n > 0 ? 6 : 3, (2 * n - 1) * (2 * n - 1)],
  ];
  final names = ['sqrt(2) ~ ', 'e       ~ ', 'pi      ~ '];
  for (var i = 0; i < 3; i++) {
    print(names[i] + calc(fs[i], 200));
  }
}
