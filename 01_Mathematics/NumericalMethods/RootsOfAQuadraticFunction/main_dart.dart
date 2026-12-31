// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math';

// 14 significant digits (D74; the values here are never exact ties), shortest form; Dart prints 1.0 and 1000000000.0 like
// Python, and an exponent gets two digits (1e-09)
String num14(Object x) {
  if (x is! double) return x.toString();
  final s = double.parse(x.toStringAsPrecision(14)).toString();
  return s.replaceFirstMapped(RegExp(r'e-(\d)$'), (m) => 'e-0${m[1]}');
}

class Complex {
  final double r, i;
  Complex(this.r, this.i);

  @override
  String toString() {
    if (i == 0.0) return num14(r);
    if (r == 0.0) return '${num14(i)}i';
    return '${num14(r)} + ${num14(i)}i';
  }
}

class Solution {
  final Object x1, x2;
  Solution(this.x1, this.x2);

  @override
  String toString() =>
      x1 == x2 ? 'X1,2 = ${num14(x1)}' : 'X1 = ${num14(x1)}, X2 = ${num14(x2)}';
}

class Equation {
  final double a, b, c;
  Equation(this.a, this.b, this.c);

  @override
  String toString() => 'Equation(${num14(a)}, ${num14(b)}, ${num14(c)})';

  late final Solution quadraticRoots = _solve();

  Solution _solve() {
    final a2 = a + a;
    final d = b * b - 4.0 * a * c; // discriminant
    if (d < 0.0) {
      final r = -b / a2;
      final i = sqrt(-d) / a2;
      return Solution(Complex(r, i), Complex(r, -i));
    }
    // avoid calculating -b +/- sqrt(d), to avoid any
    // subtractive cancellation when it is near zero.
    final r = b < 0.0 ? (-b + sqrt(d)) / a2 : (-b - sqrt(d)) / a2;
    return Solution(r, c / (a * r));
  }
}

void main() {
  final equations = [
    Equation(1.0, 22.0, -1323.0), // two distinct real roots
    Equation(6.0, -23.0, 20.0), // with a != 1.0
    Equation(1.0, -1.0e9, 1.0), // with one root near zero
    Equation(1.0, 2.0, 1.0), // one real root (double root)
    Equation(1.0, 0.0, 1.0), // two imaginary roots
    Equation(1.0, 1.0, 1.0), // two complex roots
  ];

  for (final eq in equations) {
    print('$eq\n${eq.quadraticRoots}');
  }
}
