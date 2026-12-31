// Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Point {
  final int x;
  final int y;
  const Point(this.x, this.y);

  @override
  String toString() => '($x, $y)';
}

// true if the three points make a counter-clockwise turn
bool ccw(Point a, Point b, Point c) =>
    ((b.x - a.x) * (c.y - a.y)) > ((b.y - a.y) * (c.x - a.x));

List<Point> convexHull(List<Point> input) {
  if (input.isEmpty) return [];
  // sorted by x only, ties kept in input order (a stable insertion sort), as main_py.py does
  final p = <Point>[];
  for (final q in input) {
    var i = p.length;
    while (i > 0 && p[i - 1].x > q.x) {
      i--;
    }
    p.insert(i, q);
  }
  final h = <Point>[];

  // lower hull
  for (final pt in p) {
    while (h.length >= 2 && !ccw(h[h.length - 2], h[h.length - 1], pt)) {
      h.removeLast();
    }
    h.add(pt);
  }

  // upper hull
  final t = h.length + 1;
  for (var i = p.length - 2; i >= 0; i--) {
    final pt = p[i];
    while (h.length >= t && !ccw(h[h.length - 2], h[h.length - 1], pt)) {
      h.removeLast();
    }
    h.add(pt);
  }

  h.removeLast();
  return h;
}

void main() {
  final points = [
    Point(16, 3), Point(12, 17), Point(0, 6), Point(-4, -6), Point(16, 6),
    Point(16, -7), Point(16, -3), Point(17, -4), Point(5, 19), Point(19, -8),
    Point(3, 16), Point(12, 13), Point(3, -4), Point(17, 5), Point(-3, 15),
    Point(-3, -9), Point(0, 11), Point(-9, -3), Point(-4, -2), Point(12, 10),
  ];
  final hull = convexHull(points);
  print('Convex Hull: $hull');
}
