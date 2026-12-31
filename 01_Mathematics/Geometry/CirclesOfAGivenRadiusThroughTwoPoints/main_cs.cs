// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output format (the lines of main_py.py; the error messages and the order of the checks follow main_py, the diameter case gives two equal circles; each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
using System;
using System.Globalization;
public class CirclesOfGivenRadiusThroughTwoPoints
{
    // 14 significant digits ("E13" rounds the exact value, ties to even), shortest form, ".0" on whole numbers
    static string Fmt(double x)
    {
        var s = double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
            .ToString("R", CultureInfo.InvariantCulture);
        return s.Contains('.') || s.Contains('E') ? s : s + ".0";
    }

    public static void Main()
    {
        Console.OutputEncoding = new System.Text.UTF8Encoding(false);
        double[][] values = new double[][] {
            new [] { 0.1234, 0.9876, 0.8765, 0.2345,   2 },
            new [] { 0.0,       2.0,    0.0,    0.0,   1 },
            new [] { 0.1234, 0.9876, 0.1234, 0.9876,   2 },
            new [] { 0.1234, 0.9876, 0.8765, 0.2345, 0.5 },
            new [] { 0.1234, 0.9876, 0.1234, 0.9876,   0 }
        };

        foreach (var a in values) {
            var p = new Point(a[0], a[1]);
            var q = new Point(a[2], a[3]);
            Console.Write($"Through points:\n  {p},\n  {q}\n  and radius {a[4].ToString("F6", CultureInfo.InvariantCulture)}\nYou can construct the following circles:\n");
            try {
                var centers = FindCircles(p, q, a[4]);
                Console.Write("  " + string.Join("\n  ", Array.ConvertAll(centers, c => $"Circle(x={Fmt(c.X)}, y={Fmt(c.Y)}, r={Fmt(Math.Abs(a[4]))})")) + "\n\n");
            } catch (Exception ex) {
                Console.Write("  ERROR: " + ex.Message + "\n\n");
            }
        }
    }

    static Point[] FindCircles(Point p, Point q, double radius) {
        if (radius == 0) throw new InvalidOperationException("radius of zero");
        if (p == q) throw new InvalidOperationException("coincident points gives infinite number of Circles");

        double sqDistance = Point.SquaredDistance(p, q);
        double sqDiameter = 4 * radius * radius;
        if (sqDistance > sqDiameter) throw new InvalidOperationException("separation of points > diameter");

        Point midPoint = new Point((p.X + q.X) / 2, (p.Y + q.Y) / 2);
        if (sqDistance == sqDiameter) return new [] { midPoint, midPoint };

        double d = Math.Sqrt(radius * radius - sqDistance / 4);
        double distance = Math.Sqrt(sqDistance);
        double ox = d * (q.X - p.X) / distance, oy = d * (q.Y - p.Y) / distance;
        return new [] {
            new Point(midPoint.X - oy, midPoint.Y + ox),
            new Point(midPoint.X + oy, midPoint.Y - ox)
        };
    }

    public struct Point
    {
        public Point(double x, double y) : this() {
            X = x;
            Y = y;
        }

        public double X { get; }
        public double Y { get; }

        public static bool operator ==(Point p, Point q) => p.X == q.X && p.Y == q.Y;
        public static bool operator !=(Point p, Point q) => p.X != q.X || p.Y != q.Y;

        public static double SquaredDistance(Point p, Point q) {
            double dx = q.X - p.X, dy = q.Y - p.Y;
            return dx * dx + dy * dy;
        }

        public override string ToString() => $"Pt(x={Fmt(X)}, y={Fmt(Y)})";
    }
}
