// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
class Spline {
  final double c0, c1, c2;
  const Spline(this.c0, this.c1, this.c2);
}

class Curve {
  final Spline x, y;
  const Curve(this.x, this.y);
}

Spline bernsteinToSpower(double b0, double b1, double b2) =>
    Spline(b0, (2 * b1) - b0 - b2, b2);

Spline splinePortion(Spline s, double t0, double t1) {
  final t0t0 = t0 * t0;
  final t0t1 = t0 * t1;
  final t1t1 = t1 * t1;
  final c2p1m0 = s.c2 + s.c1 - s.c0;
  return Spline(
    s.c0 + (c2p1m0 * t0) - (s.c1 * t0t0),
    (s.c1 * t1t1) - (2 * s.c1 * t0t1) + (s.c1 * t0t0),
    s.c0 + (c2p1m0 * t1) - (s.c1 * t1t1),
  );
}

Curve curvePortion(Curve c, double t0, double t1) =>
    Curve(splinePortion(c.x, t0, t1), splinePortion(c.y, t0, t1));

bool flatEnough(Curve c, double tol) {
  final dx = c.x.c2 - c.x.c0;
  final dy = c.y.c2 - c.y.c0;
  final errorSquared = 0.125 * ((c.x.c1 * c.x.c1) + (c.y.c1 * c.y.c1));
  final lengthSquared = (dx * dx) + (dy * dy);
  return errorSquared <= lengthSquared * tol * tol;
}

// Returns [x, y], or null when the segments do not intersect.
List<double>? testLineSegmentIntersection(double ax0, double ax1, double ay0, double ay1,
    double bx0, double bx1, double by0, double by1) {
  final anumer = ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0);
  final bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0);
  final denom = ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0));
  final ta = anumer / denom;
  final tb = bnumer / denom;
  if (0 <= ta && ta <= 1 && 0 <= tb && tb <= 1) {
    return [((1 - ta) * ax0) + (ta * ax1), ((1 - ta) * ay0) + (ta * ay1)];
  }
  return null;
}

bool tooClose(double x, double y, List<List<double>> pts, double spacing) {
  for (final p in pts) {
    if ((x - p[0]).abs() < spacing && (y - p[1]).abs() < spacing) return true;
  }
  return false;
}

void recursion(double tp0, double tp1, double tq0, double tq1, Curve P, Curve Q,
    double tol, double spacing, int maxPoints, List<List<double>> pts) {
  if (pts.length == maxPoints) {
    return;
  } else if (!flatEnough(curvePortion(P, tp0, tp1), tol)) {
    final tpHalf = (0.5 * tp0) + (0.5 * tp1);
    if (!flatEnough(curvePortion(Q, tq0, tq1), tol)) {
      final tqHalf = (0.5 * tq0) + (0.5 * tq1);
      recursion(tp0, tpHalf, tq0, tqHalf, P, Q, tol, spacing, maxPoints, pts);
      recursion(tp0, tpHalf, tqHalf, tq1, P, Q, tol, spacing, maxPoints, pts);
      recursion(tpHalf, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, pts);
      recursion(tpHalf, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, pts);
    } else {
      recursion(tp0, tpHalf, tq0, tq1, P, Q, tol, spacing, maxPoints, pts);
      recursion(tpHalf, tp1, tq0, tq1, P, Q, tol, spacing, maxPoints, pts);
    }
  } else if (!flatEnough(curvePortion(Q, tq0, tq1), tol)) {
    final tqHalf = (0.5 * tq0) + (0.5 * tq1);
    recursion(tp0, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, pts);
    recursion(tp0, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, pts);
  } else {
    final p1 = curvePortion(P, tp0, tp1);
    final q1 = curvePortion(Q, tq0, tq1);
    final xy = testLineSegmentIntersection(p1.x.c0, p1.x.c2, p1.y.c0, p1.y.c2,
        q1.x.c0, q1.x.c2, q1.y.c0, q1.y.c2);
    if (xy != null && !tooClose(xy[0], xy[1], pts, spacing)) {
      pts.add(xy);
    }
  }
}

void main() {
  final P = Curve(bernsteinToSpower(-1, 0, 1), bernsteinToSpower(0, 10, 0));
  final Q = Curve(bernsteinToSpower(2, -8, 2), bernsteinToSpower(1, 2, 3));
  const flatnessTolerance = 0.001;
  const pointSpacing = 0.000001; // max norm minimum spacing
  const maxPoints = 10;
  final pts = <List<double>>[];
  recursion(0, 1, 0, 1, P, Q, flatnessTolerance, pointSpacing, maxPoints, pts);
  for (final p in pts) {
    print('(${p[0].toStringAsFixed(6)}, ${p[1].toStringAsFixed(6)})');
  }
}
