// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_c.c (the Rosetta Code C++ solution subdivides bounding boxes down to 1e-7 and finds slightly different digits, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
#include <cmath>
#include <cstddef>
#include <cstdio>
#include <format>
#include <vector>

struct Spline { double c0, c1, c2; };
struct Curve { Spline x, y; };

static Spline bernsteinToSpower(double b0, double b1, double b2) {
    return {b0, (2 * b1) - b0 - b2, b2};
}

static Spline splinePortion(const Spline& s, double t0, double t1) {
    double t0_t0 = t0 * t0;
    double t0_t1 = t0 * t1;
    double t1_t1 = t1 * t1;
    double c2p1m0 = s.c2 + s.c1 - s.c0;
    Spline t;
    t.c0 = s.c0 + (c2p1m0 * t0) - (s.c1 * t0_t0);
    t.c1 = (s.c1 * t1_t1) - (2 * s.c1 * t0_t1) + (s.c1 * t0_t0);
    t.c2 = s.c0 + (c2p1m0 * t1) - (s.c1 * t1_t1);
    return t;
}

static Curve curvePortion(const Curve& c, double t0, double t1) {
    return {splinePortion(c.x, t0, t1), splinePortion(c.y, t0, t1)};
}

static bool flatEnough(const Curve& c, double tol) {
    double dx = c.x.c2 - c.x.c0;
    double dy = c.y.c2 - c.y.c0;
    double errorSquared = 0.125 * ((c.x.c1 * c.x.c1) + (c.y.c1 * c.y.c1));
    double lengthSquared = (dx * dx) + (dy * dy);
    return errorSquared <= lengthSquared * tol * tol;
}

static bool testLineSegmentIntersection(double ax0, double ax1, double ay0, double ay1,
                                        double bx0, double bx1, double by0, double by1,
                                        double& x, double& y) {
    double anumer = ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0);
    double bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0);
    double denom = ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0));
    double ta = anumer / denom;
    double tb = bnumer / denom;
    bool theyIntersect = (0 <= ta && ta <= 1 && 0 <= tb && tb <= 1);
    if (theyIntersect) {
        x = ((1 - ta) * ax0) + (ta * ax1);
        y = ((1 - ta) * ay0) + (ta * ay1);
    }
    return theyIntersect;
}

static bool tooClose(double x, double y, const std::vector<double>& xs, const std::vector<double>& ys, double spacing) {
    for (std::size_t i = 0; i < xs.size(); i++)
        if (std::fabs(x - xs[i]) < spacing && std::fabs(y - ys[i]) < spacing) return true;
    return false;
}

static void recursion(double tp0, double tp1, double tq0, double tq1, const Curve& P, const Curve& Q,
                      double tol, double spacing, std::size_t maxPoints,
                      std::vector<double>& xs, std::vector<double>& ys) {
    if (xs.size() == maxPoints) return;
    if (!flatEnough(curvePortion(P, tp0, tp1), tol)) {
        double tpHalf = (0.5 * tp0) + (0.5 * tp1);
        if (!flatEnough(curvePortion(Q, tq0, tq1), tol)) {
            double tqHalf = (0.5 * tq0) + (0.5 * tq1);
            recursion(tp0, tpHalf, tq0, tqHalf, P, Q, tol, spacing, maxPoints, xs, ys);
            recursion(tp0, tpHalf, tqHalf, tq1, P, Q, tol, spacing, maxPoints, xs, ys);
            recursion(tpHalf, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, xs, ys);
            recursion(tpHalf, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, xs, ys);
        } else {
            recursion(tp0, tpHalf, tq0, tq1, P, Q, tol, spacing, maxPoints, xs, ys);
            recursion(tpHalf, tp1, tq0, tq1, P, Q, tol, spacing, maxPoints, xs, ys);
        }
    } else if (!flatEnough(curvePortion(Q, tq0, tq1), tol)) {
        double tqHalf = (0.5 * tq0) + (0.5 * tq1);
        recursion(tp0, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, xs, ys);
        recursion(tp0, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, xs, ys);
    } else {
        Curve P1 = curvePortion(P, tp0, tp1);
        Curve Q1 = curvePortion(Q, tq0, tq1);
        double x = 0, y = 0;
        if (testLineSegmentIntersection(P1.x.c0, P1.x.c2, P1.y.c0, P1.y.c2,
                                        Q1.x.c0, Q1.x.c2, Q1.y.c0, Q1.y.c2, x, y)
            && !tooClose(x, y, xs, ys, spacing)) {
            xs.push_back(x);
            ys.push_back(y);
        }
    }
}

int main() {
    Curve P = {bernsteinToSpower(-1, 0, 1), bernsteinToSpower(0, 10, 0)};
    Curve Q = {bernsteinToSpower(2, -8, 2), bernsteinToSpower(1, 2, 3)};
    double flatnessTolerance = 0.001;
    double pointSpacing = 0.000001; // max norm minimum spacing
    std::size_t maxPoints = 10;
    std::vector<double> xs, ys;
    recursion(0, 1, 0, 1, P, Q, flatnessTolerance, pointSpacing, maxPoints, xs, ys);
    for (std::size_t i = 0; i < xs.size(); i++)
        std::puts(std::format("({:.6f}, {:.6f})", xs[i], ys[i]).c_str());
    return 0;
}
