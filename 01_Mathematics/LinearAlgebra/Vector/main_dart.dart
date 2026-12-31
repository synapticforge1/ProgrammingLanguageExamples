// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math' as math;

// 14 significant digits (D74; the values here are never exact ties), shortest form: Dart prints 1.0 and 0.5 like Python
String fmt(double x) => double.parse(x.toStringAsPrecision(14)).toString();

double hypotenuse(double leg, double otherLeg) => math.sqrt(leg * leg + otherLeg * otherLeg);

class Vector {
  final double slope;
  final double length;

  const Vector(this.slope, this.length);

  double get angle => math.atan(slope);
  double get x => length * math.sin(angle);
  double get y => length * math.cos(angle);

  Vector operator +(Vector other) {
    final newX = x + other.x;
    final newY = y + other.y;
    return Vector(newY / newX, hypotenuse(newX, newY));
  }

  Vector operator -() => Vector(slope, -length);

  Vector operator -(Vector other) => this + (-other);

  Vector operator *(double scalar) => Vector(slope, length * scalar);

  Vector operator /(double scalar) => this * (1 / scalar);

  @override
  String toString() => 'Vector(slope=${fmt(slope)}, length=${fmt(length)})';
}

void main() {
  final v1 = Vector(1, 1);

  print('Pretty print:');
  print(v1);
  print('');

  print('Addition:');
  final v2 = v1 + v1;
  print(v2);
  print('');

  print('Subtraction:');
  print(v2 - v1);
  print('');

  print('Multiplication:');
  print(v1 * 2);
  print('');

  print('Division:');
  print(v2 / 2);
}
