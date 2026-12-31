// Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
// Transliterated from main_c.c (the Rosetta Code C# solution subdivides bounding boxes down to 1e-7 and finds slightly different digits, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

var P = new Curve(Bezier.BernsteinToSpower(-1, 0, 1), Bezier.BernsteinToSpower(0, 10, 0));
var Q = new Curve(Bezier.BernsteinToSpower(2, -8, 2), Bezier.BernsteinToSpower(1, 2, 3));
double flatnessTolerance = 0.001;
double pointSpacing = 0.000001; // max norm minimum spacing
int maxPoints = 10;
var pts = new List<(double X, double Y)>();
Bezier.Recursion(0, 1, 0, 1, P, Q, flatnessTolerance, pointSpacing, maxPoints, pts);
foreach (var p in pts)
    Console.WriteLine(string.Format(CultureInfo.InvariantCulture, "({0:F6}, {1:F6})", p.X, p.Y));

record struct Spline(double C0, double C1, double C2);
record struct Curve(Spline X, Spline Y);

static class Bezier
{
    public static Spline BernsteinToSpower(double b0, double b1, double b2) =>
        new Spline(b0, (2 * b1) - b0 - b2, b2);

    static Spline SplinePortion(Spline s, double t0, double t1)
    {
        double t0t0 = t0 * t0;
        double t0t1 = t0 * t1;
        double t1t1 = t1 * t1;
        double c2p1m0 = s.C2 + s.C1 - s.C0;
        return new Spline(
            s.C0 + (c2p1m0 * t0) - (s.C1 * t0t0),
            (s.C1 * t1t1) - (2 * s.C1 * t0t1) + (s.C1 * t0t0),
            s.C0 + (c2p1m0 * t1) - (s.C1 * t1t1));
    }

    static Curve CurvePortion(Curve c, double t0, double t1) =>
        new Curve(SplinePortion(c.X, t0, t1), SplinePortion(c.Y, t0, t1));

    static bool FlatEnough(Curve c, double tol)
    {
        double dx = c.X.C2 - c.X.C0;
        double dy = c.Y.C2 - c.Y.C0;
        double errorSquared = 0.125 * ((c.X.C1 * c.X.C1) + (c.Y.C1 * c.Y.C1));
        double lengthSquared = (dx * dx) + (dy * dy);
        return errorSquared <= lengthSquared * tol * tol;
    }

    static bool TestLineSegmentIntersection(double ax0, double ax1, double ay0, double ay1,
                                            double bx0, double bx1, double by0, double by1,
                                            out double x, out double y)
    {
        double anumer = ((bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0);
        double bnumer = -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0);
        double denom = ((ax1 - ax0) * (by1 - by0) - (ay1 - ay0) * (bx1 - bx0));
        double ta = anumer / denom;
        double tb = bnumer / denom;
        x = 0; y = 0;
        if (0 <= ta && ta <= 1 && 0 <= tb && tb <= 1)
        {
            x = ((1 - ta) * ax0) + (ta * ax1);
            y = ((1 - ta) * ay0) + (ta * ay1);
            return true;
        }
        return false;
    }

    static bool TooClose(double x, double y, List<(double X, double Y)> pts, double spacing)
    {
        foreach (var p in pts)
            if (Math.Abs(x - p.X) < spacing && Math.Abs(y - p.Y) < spacing) return true;
        return false;
    }

    public static void Recursion(double tp0, double tp1, double tq0, double tq1, Curve P, Curve Q,
                                 double tol, double spacing, int maxPoints, List<(double X, double Y)> pts)
    {
        if (pts.Count == maxPoints)
        {
            return;
        }
        else if (!FlatEnough(CurvePortion(P, tp0, tp1), tol))
        {
            double tpHalf = (0.5 * tp0) + (0.5 * tp1);
            if (!FlatEnough(CurvePortion(Q, tq0, tq1), tol))
            {
                double tqHalf = (0.5 * tq0) + (0.5 * tq1);
                Recursion(tp0, tpHalf, tq0, tqHalf, P, Q, tol, spacing, maxPoints, pts);
                Recursion(tp0, tpHalf, tqHalf, tq1, P, Q, tol, spacing, maxPoints, pts);
                Recursion(tpHalf, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, pts);
                Recursion(tpHalf, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, pts);
            }
            else
            {
                Recursion(tp0, tpHalf, tq0, tq1, P, Q, tol, spacing, maxPoints, pts);
                Recursion(tpHalf, tp1, tq0, tq1, P, Q, tol, spacing, maxPoints, pts);
            }
        }
        else if (!FlatEnough(CurvePortion(Q, tq0, tq1), tol))
        {
            double tqHalf = (0.5 * tq0) + (0.5 * tq1);
            Recursion(tp0, tp1, tq0, tqHalf, P, Q, tol, spacing, maxPoints, pts);
            Recursion(tp0, tp1, tqHalf, tq1, P, Q, tol, spacing, maxPoints, pts);
        }
        else
        {
            Curve p1 = CurvePortion(P, tp0, tp1);
            Curve q1 = CurvePortion(Q, tq0, tq1);
            if (TestLineSegmentIntersection(p1.X.C0, p1.X.C2, p1.Y.C0, p1.Y.C2,
                                            q1.X.C0, q1.X.C2, q1.Y.C0, q1.Y.C2, out double x, out double y)
                && !TooClose(x, y, pts, spacing))
            {
                pts.Add((x, y));
            }
        }
    }
}
