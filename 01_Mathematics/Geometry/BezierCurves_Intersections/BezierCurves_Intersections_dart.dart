import 'dart:math';

class Point {
  double x;
  double y;

  Point(this.x, this.y);
}

class SPower {
  double c0;
  double c1;
  double c2;

  SPower(this.c0, this.c1, this.c2);

  double val(double t) {
    return (c0 + (c1 * t)) * (1.0 - t) + (c2 * t);
  }

  double centerCoef(double t0, double t1) {
    return c1 * ((t1 - t0 - t0) * t1 + (t0 * t0));
  }

  Set<double> criticalPoints() {
    Set<double> critpoints = {};
    if (c1 != 0) {
      if (c0 == c2) {
        critpoints = {0.5};
      } else {
        double t = (0.5 * (c2 + c1 - c0)) / c1;
        if (0.0 < t && t < 1.0) {
          critpoints = {t};
        }
      }
    }
    return critpoints;
  }
}

class Curve {
  SPower x;
  SPower y;

  Curve(this.x, this.y);

  static Curve fromControls(Point ctl0, Point ctl1, Point ctl2) {
    double c0x = ctl0.x;
    double c0y = ctl0.y;
    double c1x = (2.0 * ctl1.x) - ctl0.x - ctl2.x;
    double c1y = (2.0 * ctl1.y) - ctl0.y - ctl2.y;
    double c2x = ctl2.x;
    double c2y = ctl2.y;
    return Curve(SPower(c0x, c1x, c2x), SPower(c0y, c1y, c2y));
  }

  Point val(double t) {
    return Point(x.val(t), y.val(t));
  }

  Set<double> criticalPoints() {
    return (x.criticalPoints() | y.criticalPoints());
  }
}

class Portion {
  static const int defaultNumPieces = 2;

  Curve curve;
  double t0;
  double t1;
  Point endpt0;
  Point endpt1;

  Portion(this.curve, this.t0, this.t1, this.endpt0, this.endpt1);

  bool flatEnough(double tol) {
    double xcentercoef = curve.x.centerCoef(t0, t1);
    double ycentercoef = curve.y.centerCoef(t0, t1);
    double xlen = endpt1.x - endpt0.x;
    double ylen = endpt1.y - endpt0.y;
    return compareLengths(0.25 * xcentercoef, 0.25 * ycentercoef, tol * xlen, tol * ylen) <= 0;
  }

  Iterable<Portion> split({int numPieces = defaultNumPieces}) sync* {
    assert(numPieces >= 2);
    double k = 1.0 / numPieces;
    List<double> ts = [(1.0 - (k * i)) * t0 + (k * i) * t1 for (int i = 1; i < numPieces)];
    List<Point> vals = [curve.val(t) for (double t in ts)];
    ts = [t0, ...ts, t1];
    vals = [endpt0, ...vals, endpt1];
    for (int i = 0; i < ts.length - 1; i++) {
      yield Portion(curve, ts[i], ts[i + 1], vals[i], vals[i + 1]);
    }
  }
}

Iterable<Point> findIntersections(Curve p, Curve q, double tol) sync* {
  Set<double> tp = {0.0, ...p.criticalPoints(), 1.0};
  Set<double> tq = {0.0, ...q.criticalPoints(), 1.0};
  Set<Portion> workload = {
    for (double i = 0; i < tp.length - 1; i++)
      for (double j = 0; j < tq.length - 1; j++)
        Portion(p, tp.elementAt(i), tp.elementAt(i + 1), p.val(tp.elementAt(i)), p.val(tp.elementAt(i + 1))),
        Portion(q, tq.elementAt(j), tq.elementAt(j + 1), q.val(tq.elementAt(j)), q.val(tq.elementAt(j + 1)))
  };
  while (workload.isNotEmpty) {
    Portion pportion = workload.first;
    workload.remove(pportion);
    if (rectanglesOverlap(pportion.endpt0, pportion.endpt1, qportion.endpt0, qportion.endpt1)) {
      if (pportion.flatEnough(tol)) {
        if (qportion.flatEnough(tol)) {
          List<double> params = segmentParameters(pportion.endpt0, pportion.endpt1, qportion.endpt0, qportion.endpt1);
          if (params != null) {
            double tp = (1 - params[0]) * pportion.t0 + params[0] * pportion.t1;
            double tq = (1 - params[1]) * qportion.t0 + params[1] * qportion.t1;
            yield Point(tp, tq);
          }
        } else {
          workload.addAll(qportion.split());
        }
      } else {
        if (qportion.flatEnough(tol)) {
          workload.addAll(pportion.split());
        } else {
          workload.addAll({
            for (Portion pport in pportion.split())
              for (Portion qport in qportion.split())
                Portion(pport.curve, pport.t0, pport.t1, pport.endpt0, pport.endpt1),
                Portion(qport.curve, qport.t0, qport.t1, qport.endpt0, qport.endpt1)
          });
        }
      }
    }
  }
}

bool rectanglesOverlap(Point a0, Point a1, Point b0, Point b1) {
  return ((min(a0.x, a1.x) <= max(b0.x, b1.x)) &&
      (min(b0.x, b1.x) <= max(a0.x, a1.x)) &&
      (min(a0.y, a1.y) <= max(b0.y, b1.y)) &&
      (min(b0.y, b1.y) <= max(a0.y, a1.y)));
}

List<double> segmentParameters(Point a0, Point a1, Point b0, Point b1) {
  double axdiff = a1.x - a0.x;
  double aydiff = a1.y - a0.y;
  double bxdiff = b1.x - b0.x;
  double bydiff = b1.y - b0.y;
  double denom = (axdiff * bydiff) - (aydiff * bxdiff);
  double anumer = ((bxdiff * a0.y) - (bydiff * a0.x) + (b0.x * b1.y) - (b1.x * b0.y));
  double ta = anumer / denom;
  if (0.0 <= ta && ta <= 1.0) {
    double bnumer = -((axdiff * b0.y) - (aydiff * b0.x) + (a0.x * a1.y) - (a1.x * a0.y));
    double tb = bnumer / denom;
    if (0.0 <= tb && tb <= 1.0) {
      return [ta, tb];
    }
  }
  return null;
}

double compareLengths(double ax, double ay, double bx, double by) {
  double len_a = max(ax.abs(), ay.abs());
  double len_b = max(bx.abs(), by.abs());
  if (len_a < len_b) {
    return -1;
  } else if (len_a > len_b) {
    return 1;
  } else {
    return 0;
  }
}

void main() {
  double flatnessTolerance = 0.0001;
  double minimumSpacing = 0.000001;
  Curve p = Curve.fromControls(Point(-1.0, 0.0), Point(0.0, 10.0), Point(1.0, 0.0));
  Curve q = Curve.fromControls(Point(2.0, 1.0), Point(-8.0, 2.0), Point(2.0, 3.0));
  Map<double, List<Point>> intersections = {};
  for (Point tpq in findIntersections(p, q, flatnessTolerance)) {
    double tp = tpq.x;
    double tq = tpq.y;
    Point pval = p.val(tp);
    Point qval = q.val(tq);
    if (intersections.keys.every((t) =>
        (minimumSpacing <= length(pval.x - intersections[t][1].x, pval.y - intersections[t][1].y)) &&
        (minimumSpacing <= length(qval.x - intersections[t][3].x, qval.y - intersections[t][3].y)))) {
      intersections[tp] = [tp, pval, tq, qval];
    }
  }
  print('');
  print('          convex up                ' + '                   convex left');
  for (double k in intersections.keys.toList()..sort()) {
    List<Point> intersection = intersections[k];
    double tp = intersection[0];
    double tq = intersection[2];
    Point pointp = intersection[1];
    Point pointq = intersection[3];
    print(
        ' ${tp.toStringAsFixed(8)}   (${pointp.x.toStringAsFixed(8)}, ${pointp.y.toStringAsFixed(8)})     ${tq.toStringAsFixed(8)}   (${pointq.x.toStringAsFixed(8)}, ${pointq.y.toStringAsFixed(8)})');
  }
  print('');
}


