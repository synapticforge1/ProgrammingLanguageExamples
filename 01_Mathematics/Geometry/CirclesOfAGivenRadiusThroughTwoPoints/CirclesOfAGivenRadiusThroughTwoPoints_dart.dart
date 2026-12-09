import 'dart:math';

class Pt {
  final double x;
  final double y;

  Pt(this.x, this.y);

  @override
  String toString() => 'Pt(x: $x, y: $y)';
}

class Circle {
  final double x;
  final double y;
  final double r;

  Circle(this.x, this.y, this.r);

  @override
  String toString() => 'Circle(x: $x, y: $y, r: $r)';
}

List<Circle> circlesFromP1P2R(Pt p1, Pt p2, double r) {
  if (r == 0.0) {
    throw ArgumentError('radius of zero');
  }
  final double x1 = p1.x, y1 = p1.y, x2 = p2.x, y2 = p2.y;
  if (p1 == p2) {
    throw ArgumentError('coincident points gives infinite number of Circles');
  }

  final double dx = x2 - x1, dy = y2 - y1;

  final double q = sqrt(dx * dx + dy * dy);
  if (q > 2.0 * r) {
    throw ArgumentError('separation of points > diameter');
  }

  final double x3 = (x1 + x2) / 2, y3 = (y1 + y2) / 2;

  final double d = sqrt(r * r - (q / 2) * (q / 2));

  final Circle c1 = Circle(x3 - d * dy / q, y3 + d * dx / q, r.abs());
  final Circle c2 = Circle(x3 + d * dy / q, y3 - d * dx / q, r.abs());

  return [c1, c2];
}

void main() {
  final List<Pt> points = [
    Pt(0.1234, 0.9876),
    Pt(0.8765, 0.2345),
    Pt(0.0000, 2.0000),
    Pt(0.0000, 0.0000),
    Pt(0.1234, 0.9876),
    Pt(0.1234, 0.9876),
    Pt(0.1234, 0.9876),
    Pt(0.8765, 0.2345),
    Pt(0.1234, 0.9876),
    Pt(0.1234, 0.9876)
  ];
  final List<double> radii = [2.0, 1.0, 2.0, 0.5, 0.0];

  for (int i = 0; i < points.length; i += 2) {
    final Pt p1 = points[i];
    final Pt p2 = points[i + 1];
    final double r = radii[i ~/ 2];
    print(
        'Through points:\n  $p1,\n  $p2\n  and radius $r\nYou can construct the following circles:');
    try {
      final List<Circle> circles = circlesFromP1P2R(p1, p2, r);
      print('  ${circles[0]}\n  ${circles[1]}\n');
    } on ArgumentError catch (e) {
      print('  ERROR: ${e.message}\n');
    }
  }
}
