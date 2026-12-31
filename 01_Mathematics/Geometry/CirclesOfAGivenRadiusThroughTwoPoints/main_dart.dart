// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math' as math;

// 14 significant digits (D74; the values here are never exact ties), shortest form: Dart prints 1.0 and 0.5 like Python
String fmt(double x) => double.parse(x.toStringAsPrecision(14)).toString();

class Pt {
  final double x, y;
  const Pt(this.x, this.y);

  @override
  String toString() => 'Pt(x=${fmt(x)}, y=${fmt(y)})';
}

class Circle {
  final double x, y, r;
  const Circle(this.x, this.y, this.r);

  @override
  String toString() => 'Circle(x=${fmt(x)}, y=${fmt(y)}, r=${fmt(r)})';
}

List<Circle> circlesFromP1P2R(Pt p1, Pt p2, double r) {
  if (r == 0.0) {
    throw ArgumentError('radius of zero');
  }
  if (p1.x == p2.x && p1.y == p2.y) {
    throw ArgumentError('coincident points gives infinite number of Circles');
  }
  // delta x, delta y between points
  final dx = p2.x - p1.x, dy = p2.y - p1.y;
  // dist between points
  final q = math.sqrt(dx * dx + dy * dy);
  if (q > 2.0 * r) {
    throw ArgumentError('separation of points > diameter');
  }
  // halfway point
  final x3 = (p1.x + p2.x) / 2, y3 = (p1.y + p2.y) / 2;
  // distance along the mirror line
  final d = math.sqrt(r * r - (q / 2) * (q / 2));
  return [
    Circle(x3 - d * dy / q, y3 + d * dx / q, r.abs()),
    Circle(x3 + d * dy / q, y3 - d * dx / q, r.abs()),
  ];
}

void main() {
  final tests = [
    [const Pt(0.1234, 0.9876), const Pt(0.8765, 0.2345), 2.0],
    [const Pt(0.0000, 2.0000), const Pt(0.0000, 0.0000), 1.0],
    [const Pt(0.1234, 0.9876), const Pt(0.1234, 0.9876), 2.0],
    [const Pt(0.1234, 0.9876), const Pt(0.8765, 0.2345), 0.5],
    [const Pt(0.1234, 0.9876), const Pt(0.1234, 0.9876), 0.0],
  ];
  for (final t in tests) {
    final p1 = t[0] as Pt, p2 = t[1] as Pt, r = t[2] as double;
    print('Through points:\n  $p1,\n  $p2\n  and radius ${r.toStringAsFixed(6)}\nYou can construct the following circles:');
    try {
      final c = circlesFromP1P2R(p1, p2, r);
      print('  ${c[0]}\n  ${c[1]}\n');
    } on ArgumentError catch (e) {
      print('  ERROR: ${e.message}\n');
    }
  }
}
