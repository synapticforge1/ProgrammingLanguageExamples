// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
import std::io;
import std::math;

struct Spline
{
    double c0;
    double c1;
    double c2;
}

struct Curve
{
    Spline x;
    Spline y;
}

const int MAX_POINTS = 10;
double[MAX_POINTS] found_x;
double[MAX_POINTS] found_y;
int found_n = 0;

fn Spline bernstein_to_spower(double b0, double b1, double b2)
{
    return { b0, (2 * b1) - b0 - b2, b2 };
}

fn Spline spline_portion(Spline s, double t0, double t1)
{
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

fn Curve curve_portion(Curve c, double t0, double t1)
{
    return { spline_portion(c.x, t0, t1), spline_portion(c.y, t0, t1) };
}

fn bool flat_enough(Curve c, double tol)
{
    double dx = c.x.c2 - c.x.c0;
    double dy = c.y.c2 - c.y.c0;
    double error_squared = 0.125 * ((c.x.c1 * c.x.c1) + (c.y.c1 * c.y.c1));
    double length_squared = (dx * dx) + (dy * dy);
    return error_squared <= length_squared * tol * tol;
}

fn bool test_line_segment_intersection(double ax0, double ax1, double ay0, double ay1,
                                       double bx0, double bx1, double by0, double by1,
                                       double* x, double* y)
{
    double anumer = ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0);
    double bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0);
    double denom = ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0));
    double ta = anumer / denom;
    double tb = bnumer / denom;
    if (0 <= ta && ta <= 1 && 0 <= tb && tb <= 1)
    {
        *x = ((1 - ta) * ax0) + (ta * ax1);
        *y = ((1 - ta) * ay0) + (ta * ay1);
        return true;
    }
    return false;
}

fn bool too_close(double x, double y, double spacing)
{
    for (int i = 0; i < found_n; i++)
    {
        if (math::abs(x - found_x[i]) < spacing && math::abs(y - found_y[i]) < spacing) return true;
    }
    return false;
}

fn void recursion(double tp0, double tp1, double tq0, double tq1, Curve p, Curve q, double tol, double spacing)
{
    if (found_n == MAX_POINTS)
    {
        return;
    }
    else if (!flat_enough(curve_portion(p, tp0, tp1), tol))
    {
        double tp_half = (0.5 * tp0) + (0.5 * tp1);
        if (!flat_enough(curve_portion(q, tq0, tq1), tol))
        {
            double tq_half = (0.5 * tq0) + (0.5 * tq1);
            recursion(tp0, tp_half, tq0, tq_half, p, q, tol, spacing);
            recursion(tp0, tp_half, tq_half, tq1, p, q, tol, spacing);
            recursion(tp_half, tp1, tq0, tq_half, p, q, tol, spacing);
            recursion(tp_half, tp1, tq_half, tq1, p, q, tol, spacing);
        }
        else
        {
            recursion(tp0, tp_half, tq0, tq1, p, q, tol, spacing);
            recursion(tp_half, tp1, tq0, tq1, p, q, tol, spacing);
        }
    }
    else if (!flat_enough(curve_portion(q, tq0, tq1), tol))
    {
        double tq_half = (0.5 * tq0) + (0.5 * tq1);
        recursion(tp0, tp1, tq0, tq_half, p, q, tol, spacing);
        recursion(tp0, tp1, tq_half, tq1, p, q, tol, spacing);
    }
    else
    {
        Curve p1 = curve_portion(p, tp0, tp1);
        Curve q1 = curve_portion(q, tq0, tq1);
        double x;
        double y;
        if (test_line_segment_intersection(p1.x.c0, p1.x.c2, p1.y.c0, p1.y.c2,
                                           q1.x.c0, q1.x.c2, q1.y.c0, q1.y.c2, &x, &y)
            && !too_close(x, y, spacing))
        {
            found_x[found_n] = x;
            found_y[found_n] = y;
            found_n++;
        }
    }
}

fn void main()
{
    Curve p = { bernstein_to_spower(-1, 0, 1), bernstein_to_spower(0, 10, 0) };
    Curve q = { bernstein_to_spower(2, -8, 2), bernstein_to_spower(1, 2, 3) };
    double flatness_tolerance = 0.001;
    double point_spacing = 0.000001; // max norm minimum spacing
    recursion(0, 1, 0, 1, p, q, flatness_tolerance, point_spacing);
    for (int i = 0; i < found_n; i++)
    {
        io::printfn("(%.6f, %.6f)", found_x[i], found_y[i]);
    }
}
