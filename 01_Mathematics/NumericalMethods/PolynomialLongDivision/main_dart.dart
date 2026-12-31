// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

int degree(List<num> poly) {
  while (poly.isNotEmpty && poly.last == 0) {
    poly.removeLast(); // normalize
  }
  return poly.length - 1;
}

(List<num>, List<num>) polyDiv(List<num> N, List<num> D) {
  final dD = degree(D);
  var dN = degree(N);
  if (dD < 0) throw ArgumentError('division by zero');
  List<num> q;
  if (dN >= dD) {
    q = List<num>.filled(dN, 0);
    while (dN >= dD) {
      var d = <num>[...List.filled(dN - dD, 0), ...D];
      final mult = q[dN - dD] = N.last / d.last;
      d = [for (final coeff in d) coeff * mult];
      N = [for (var i = 0; i < N.length; i++) N[i] - d[i]];
      dN = degree(N);
    }
  } else {
    q = [0];
  }
  return (q, N);
}

void main() {
  stdout.write('POLYNOMIAL LONG DIVISION\n');
  final N = <num>[-42, 0, -12, 1];
  final D = <num>[-3, 1, 0, 0];
  stdout.write('  $N / $D =\n');
  final (q, r) = polyDiv(N, D);
  stdout.write(' $q remainder $r\n');
}
