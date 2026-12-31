// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
fn String fmt(double x)
{
    String s = string::tformat("%.14g", x);
    foreach (c : s)
    {
        if (c == '.' || c == 'e') return s;
    }
    return string::tformat("%s.0", s);
}

struct Pt
{
    double x;
    double y;
}

struct Circle
{
    double x;
    double y;
    double r;
}

// returns the error text, or "" when both circles were computed
fn String circles_from_p1p2r(Pt p1, Pt p2, double r, Circle* c1, Circle* c2)
{
    if (r == 0.0) return "radius of zero";
    if (p1.x == p2.x && p1.y == p2.y) return "coincident points gives infinite number of Circles";
    // delta x, delta y between points
    double dx = p2.x - p1.x;
    double dy = p2.y - p1.y;
    // dist between points
    double q = math::sqrt(dx * dx + dy * dy);
    if (q > 2.0 * r) return "separation of points > diameter";
    // halfway point
    double x3 = (p1.x + p2.x) / 2;
    double y3 = (p1.y + p2.y) / 2;
    // distance along the mirror line
    double d = math::sqrt(r * r - (q / 2) * (q / 2));
    *c1 = { x3 - d * dy / q, y3 + d * dx / q, math::abs(r) };
    *c2 = { x3 + d * dy / q, y3 - d * dx / q, math::abs(r) };
    return "";
}

fn void main()
{
    Pt[5] p1s = { { 0.1234, 0.9876 }, { 0.0, 2.0 }, { 0.1234, 0.9876 }, { 0.1234, 0.9876 }, { 0.1234, 0.9876 } };
    Pt[5] p2s = { { 0.8765, 0.2345 }, { 0.0, 0.0 }, { 0.1234, 0.9876 }, { 0.8765, 0.2345 }, { 0.1234, 0.9876 } };
    double[5] rs = { 2.0, 1.0, 2.0, 0.5, 0.0 };
    for (int i = 0; i < 5; i++)
    {
        io::printfn("Through points:\n  Pt(x=%s, y=%s),\n  Pt(x=%s, y=%s)\n  and radius %f\nYou can construct the following circles:",
            fmt(p1s[i].x), fmt(p1s[i].y), fmt(p2s[i].x), fmt(p2s[i].y), rs[i]);
        Circle c1;
        Circle c2;
        String err = circles_from_p1p2r(p1s[i], p2s[i], rs[i], &c1, &c2);
        if (err.len > 0)
        {
            io::printfn("  ERROR: %s\n", err);
        }
        else
        {
            io::printfn("  Circle(x=%s, y=%s, r=%s)", fmt(c1.x), fmt(c1.y), fmt(c1.r));
            io::printfn("  Circle(x=%s, y=%s, r=%s)\n", fmt(c2.x), fmt(c2.y), fmt(c2.r));
        }
    }
}
