// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
// valac is not linked with -lm, so the absolute value is written out instead of calling Math.fabs.

struct Spline {
    public double c0;
    public double c1;
    public double c2;
}

struct Curve {
    public Spline x;
    public Spline y;
}

Spline bernstein_to_spower (double b0, double b1, double b2) {
    return Spline () { c0 = b0, c1 = (2 * b1) - b0 - b2, c2 = b2 };
}

Spline spline_portion (Spline s, double t0, double t1) {
    double t0_t0 = t0 * t0;
    double t0_t1 = t0 * t1;
    double t1_t1 = t1 * t1;
    double c2p1m0 = s.c2 + s.c1 - s.c0;
    return Spline () {
        c0 = s.c0 + (c2p1m0 * t0) - (s.c1 * t0_t0),
        c1 = (s.c1 * t1_t1) - (2 * s.c1 * t0_t1) + (s.c1 * t0_t0),
        c2 = s.c0 + (c2p1m0 * t1) - (s.c1 * t1_t1)
    };
}

Curve curve_portion (Curve c, double t0, double t1) {
    return Curve () { x = spline_portion (c.x, t0, t1), y = spline_portion (c.y, t0, t1) };
}

bool flat_enough (Curve c, double tol) {
    double dx = c.x.c2 - c.x.c0;
    double dy = c.y.c2 - c.y.c0;
    double error_squared = 0.125 * ((c.x.c1 * c.x.c1) + (c.y.c1 * c.y.c1));
    double length_squared = (dx * dx) + (dy * dy);
    return error_squared <= length_squared * tol * tol;
}

bool test_line_segment_intersection (double ax0, double ax1, double ay0, double ay1,
                                     double bx0, double bx1, double by0, double by1,
                                     out double x, out double y) {
    double anumer = ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0);
    double bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0);
    double denom = ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0));
    double ta = anumer / denom;
    double tb = bnumer / denom;
    x = 0;
    y = 0;
    if (0 <= ta && ta <= 1 && 0 <= tb && tb <= 1) {
        x = ((1 - ta) * ax0) + (ta * ax1);
        y = ((1 - ta) * ay0) + (ta * ay1);
        return true;
    }
    return false;
}

double dabs (double v) {
    return v < 0 ? -v : v;
}

bool too_close (double x, double y, double[] xs, double[] ys, int n, double spacing) {
    for (int i = 0; i < n; i++) {
        if (dabs (x - xs[i]) < spacing && dabs (y - ys[i]) < spacing) {
            return true;
        }
    }
    return false;
}

void recursion (double tp0, double tp1, double tq0, double tq1, Curve P, Curve Q,
                double tol, double spacing, int max_points, double[] xs, double[] ys, ref int n) {
    if (n == max_points) {
        return;
    } else if (!flat_enough (curve_portion (P, tp0, tp1), tol)) {
        double tp_half = (0.5 * tp0) + (0.5 * tp1);
        if (!flat_enough (curve_portion (Q, tq0, tq1), tol)) {
            double tq_half = (0.5 * tq0) + (0.5 * tq1);
            recursion (tp0, tp_half, tq0, tq_half, P, Q, tol, spacing, max_points, xs, ys, ref n);
            recursion (tp0, tp_half, tq_half, tq1, P, Q, tol, spacing, max_points, xs, ys, ref n);
            recursion (tp_half, tp1, tq0, tq_half, P, Q, tol, spacing, max_points, xs, ys, ref n);
            recursion (tp_half, tp1, tq_half, tq1, P, Q, tol, spacing, max_points, xs, ys, ref n);
        } else {
            recursion (tp0, tp_half, tq0, tq1, P, Q, tol, spacing, max_points, xs, ys, ref n);
            recursion (tp_half, tp1, tq0, tq1, P, Q, tol, spacing, max_points, xs, ys, ref n);
        }
    } else if (!flat_enough (curve_portion (Q, tq0, tq1), tol)) {
        double tq_half = (0.5 * tq0) + (0.5 * tq1);
        recursion (tp0, tp1, tq0, tq_half, P, Q, tol, spacing, max_points, xs, ys, ref n);
        recursion (tp0, tp1, tq_half, tq1, P, Q, tol, spacing, max_points, xs, ys, ref n);
    } else {
        Curve p1 = curve_portion (P, tp0, tp1);
        Curve q1 = curve_portion (Q, tq0, tq1);
        double x, y;
        if (test_line_segment_intersection (p1.x.c0, p1.x.c2, p1.y.c0, p1.y.c2,
                                            q1.x.c0, q1.x.c2, q1.y.c0, q1.y.c2, out x, out y)
            && !too_close (x, y, xs, ys, n, spacing)) {
            xs[n] = x;
            ys[n] = y;
            n++;
        }
    }
}

void main () {
    Curve P = Curve () { x = bernstein_to_spower (-1, 0, 1), y = bernstein_to_spower (0, 10, 0) };
    Curve Q = Curve () { x = bernstein_to_spower (2, -8, 2), y = bernstein_to_spower (1, 2, 3) };
    double flatness_tolerance = 0.001;
    double point_spacing = 0.000001; // max norm minimum spacing
    int max_points = 10;
    double[] xs = new double[max_points];
    double[] ys = new double[max_points];
    int n = 0;
    recursion (0, 1, 0, 1, P, Q, flatness_tolerance, point_spacing, max_points, xs, ys, ref n);
    for (int i = 0; i < n; i++) {
        print ("(%.6f, %.6f)\n", xs[i], ys[i]);
    }
}
