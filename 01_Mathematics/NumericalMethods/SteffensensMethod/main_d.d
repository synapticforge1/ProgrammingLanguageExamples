// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.math : abs, isNaN;
import std.stdio;

alias Fun = double function(double);

double aitken(Fun f, double p0) {
    double p1 = f(p0);
    double p2 = f(p1);
    double p1m0 = p1 - p0;
    return p0 - p1m0 * p1m0 / (p2 - 2.0 * p1 + p0);
}

double steffensenAitken(Fun f, double pinit, double tol, int maxiter) {
    double p0 = pinit;
    double p = aitken(f, p0);
    int iter = 1;
    while (abs(p - p0) > tol && iter < maxiter) {
        p0 = p;
        p = aitken(f, p0);
        ++iter;
    }
    if (abs(p - p0) > tol) return double.nan;
    return p;
}

double deCasteljau(double c0, double c1, double c2, double t) {
    double s = 1.0 - t;
    double c01 = s * c0 + t * c1;
    double c12 = s * c1 + t * c2;
    return s * c01 + t * c12;
}

double xConvexLeftParabola(double t) {
    return deCasteljau(2.0, -8.0, 2.0, t);
}

double yConvexRightParabola(double t) {
    return deCasteljau(1.0, 2.0, 3.0, t);
}

double implicitEquation(double x, double y) {
    return 5.0 * x * x + y - 5.0;
}

double f(double t) {
    double x = xConvexLeftParabola(t);
    double y = yConvexRightParabola(t);
    return implicitEquation(x, y) + t;
}

void main() {
    double t0 = 0.0;
    foreach (i; 0 .. 11) {
        writef("t0 = %.1f : ", t0);
        double t = steffensenAitken(&f, t0, 0.00000001, 1000);
        if (isNaN(t)) {
            writeln("no answer");
        } else {
            double x = xConvexLeftParabola(t);
            double y = yConvexRightParabola(t);
            if (abs(implicitEquation(x, y)) <= 0.000001) {
                writefln("intersection at (%.10f, %.10f)", x, y);
            } else {
                writeln("spurious solution");
            }
        }
        t0 += 0.1;
    }
}
