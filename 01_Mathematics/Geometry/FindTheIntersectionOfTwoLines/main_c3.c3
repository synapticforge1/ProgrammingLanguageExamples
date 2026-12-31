// Rosetta Code: Find the intersection of two lines - https://rosettacode.org/wiki/Find_the_intersection_of_two_lines
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Point
{
    double x;
    double y;
}

fn bool line_intersect(double ax1, double ay1, double ax2, double ay2, double bx1, double by1, double bx2, double by2, Point* out)
{
    double d = (by2 - by1) * (ax2 - ax1) - (bx2 - bx1) * (ay2 - ay1);
    if (d == 0.0) return false;
    double ua = ((bx2 - bx1) * (ay1 - by1) - (by2 - by1) * (ax1 - bx1)) / d;
    double ub = ((ax2 - ax1) * (ay1 - by1) - (ay2 - ay1) * (ax1 - bx1)) / d;
    if (!(0.0 <= ua && ua <= 1.0 && 0.0 <= ub && ub <= 1.0)) return false;
    out.x = ax1 + ua * (ax2 - ax1);
    out.y = ay1 + ua * (ay2 - ay1);
    return true;
}

fn void main()
{
    Point pt;
    // one decimal (the result is exactly 5.0)
    if (line_intersect(4.0, 0.0, 6.0, 10.0, 0.0, 3.0, 10.0, 7.0, &pt))
    {
        io::printfn("(%.1f, %.1f)", pt.x, pt.y);
    }
    else
    {
        io::printn("None");
    }
}
