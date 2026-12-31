// Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math' as math;

// An uncertain number: a value with a one-sigma error (delta). An operand is another I or a plain number.
class I {
  final double value;
  final double delta;
  I(num value, [num delta = 0.0]) : value = value.toDouble(), delta = delta.toDouble().abs();

  I reciprocal() => I(1.0 / value, delta / (value * value));

  // 14 significant digits (D74: the last digits of the full values depend on the math library; the values here are never exact ties), shortest form: Dart prints 1.0 and 0.5 like Python
  static String fmt(double x) => double.parse(x.toStringAsPrecision(14)).toString();

  @override
  String toString() => 'I(value=${fmt(value)}, delta=${fmt(delta)})';

  I operator -() => I(-value, delta);

  I operator +(Object other) {
    if (other is I) return I(value + other.value, math.sqrt(delta * delta + other.delta * other.delta));
    return I(value + (other as num), delta);
  }

  I operator -(Object other) => this + (other is I ? -other : -(other as num));

  I operator *(Object other) {
    if (other is I) {
      final f = value * other.value;
      final a = delta / value, b = other.delta / other.value;
      return I(f, f * math.sqrt(a * a + b * b));
    }
    final c = (other as num).toDouble();
    return I(value * c, delta * c);
  }

  I operator /(Object other) {
    if (other is I) return this * other.reciprocal();
    final c = (other as num).toDouble();
    return I(value / c, delta / c);
  }

  I pow(num c) {
    final f = math.pow(value, c).toDouble();
    return I(f, f * c * (delta / value));
  }
}

I distance((I, I) p1, (I, I) p2) {
  final dx = p1.$1 - p2.$1;
  final dy = p1.$2 - p2.$2;
  return (dx.pow(2) + dy.pow(2)).pow(0.5);
}

void main() {
  final x1 = I(100, 1.1);
  final x2 = I(200, 2.2);
  final y1 = I(50, 1.2);
  final y2 = I(100, 2.3);

  final p1 = (x1, y1), p2 = (x2, y2);
  print('Distance between points');
  print('  p1: ($x1, $y1)');
  print('  and p2: ($x2, $y2)');
  print('  = ${distance(p1, p2)}');
}
