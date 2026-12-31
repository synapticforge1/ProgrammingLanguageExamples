// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output format (the lines of main_py.py; each value rounded to 14 significant digits with %.14g, D74; the old "in { } body { }" contract syntax and the Tuple formatting are replaced by what current LDC needs). See ATTRIBUTION.md.
import std.stdio, std.typecons, std.math, std.format, std.string;

class ValueException : Exception {
    this(string msg_) pure { super(msg_); }
}

struct V2 { double x, y; }
struct Circle { double x, y, r; }

// %.14g, plus ".0" on a whole number (Python's repr)
string fmt(double x) {
    auto s = format("%.14g", x);
    return (s.indexOf('.') < 0 && s.indexOf('e') < 0) ? s ~ ".0" : s;
}

string showV2(V2 v) { return "Pt(x=" ~ fmt(v.x) ~ ", y=" ~ fmt(v.y) ~ ")"; }
string showCircle(Circle c) { return "Circle(x=" ~ fmt(c.x) ~ ", y=" ~ fmt(c.y) ~ ", r=" ~ fmt(c.r) ~ ")"; }

/**Following explanation at:
http://mathforum.org/library/drmath/view/53027.html
*/
Tuple!(Circle, Circle)
circlesFromTwoPointsAndRadius(in V2 p1, in V2 p2, in double r)
pure {
    assert(r >= 0, "radius can't be negative");

    enum nBits = 40;

    if (r.abs < (1.0 / (2.0 ^^ nBits)))
        throw new ValueException("radius of zero");

    if (feqrel(p1.x, p2.x) >= nBits &&
        feqrel(p1.y, p2.y) >= nBits)
        throw new ValueException("coincident points gives" ~
                                 " infinite number of Circles");

    // Delta between points.
    immutable d = V2(p2.x - p1.x, p2.y - p1.y);

    // Distance between points.
    immutable q = sqrt(d.x ^^ 2 + d.y ^^ 2);
    if (q > 2.0 * r)
        throw new ValueException("separation of points > diameter");

    // Halfway point.
    immutable h = V2((p1.x + p2.x) / 2, (p1.y + p2.y) / 2);

    // Distance along the mirror line.
    immutable dm = sqrt(r ^^ 2 - (q / 2) ^^ 2);

    return typeof(return)(
        Circle(h.x - dm * d.y / q, h.y + dm * d.x / q, r.abs),
        Circle(h.x + dm * d.y / q, h.y - dm * d.x / q, r.abs));
}

void main() {
    foreach (immutable t; [
                 tuple(V2(0.1234, 0.9876), V2(0.8765, 0.2345), 2.0),
                 tuple(V2(0.0000, 2.0000), V2(0.0000, 0.0000), 1.0),
                 tuple(V2(0.1234, 0.9876), V2(0.1234, 0.9876), 2.0),
                 tuple(V2(0.1234, 0.9876), V2(0.8765, 0.2345), 0.5),
                 tuple(V2(0.1234, 0.9876), V2(0.1234, 0.9876), 0.0)]) {
        writef("Through points:\n  %s,\n  %s\n  and radius %f\n" ~
                 "You can construct the following circles:\n", showV2(t[0]), showV2(t[1]), t[2]);
        try {
            auto c = circlesFromTwoPointsAndRadius(t[0], t[1], t[2]);
            writef("  %s\n  %s\n\n", showCircle(c[0]), showCircle(c[1]));
        } catch (ValueException v)
            writef("  ERROR: %s\n\n", v.msg);
    }
}
