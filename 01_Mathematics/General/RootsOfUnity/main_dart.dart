// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math' as math;

// 14 significant digits (D74; the values here are never exact ties), shortest form: Dart prints 1.0 and 0.5 like Python
String fmt(double x) => double.parse(x.toStringAsPrecision(14)).toString();

class Complex {
  final double r, i;
  Complex(this.r, this.i);

  @override
  String toString() {
    if (i == 0.0) return fmt(r);
    if (r == 0.0) return '${fmt(i)}i';
    return '${fmt(r)} + ${fmt(i)}i';
  }
}

List<Complex> unityRoots(int n) {
  final result = <Complex>[];
  for (var k = 1; k < n; k++) {
    final a = k * 2 * math.pi / n;
    var r = math.cos(a);
    var i = math.sin(a);
    if (r.abs() < 1e-6) r = 0.0;
    if (i.abs() < 1e-6) i = 0.0;
    result.add(Complex(r, i));
  }
  return result;
}

void main() {
  for (var n = 1; n <= 5; n++) {
    print('[${['1', ...unityRoots(n).map((c) => c.toString())].join(', ')}]');
  }
}
