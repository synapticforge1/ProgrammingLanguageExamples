// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output: it prints the vertices (each value rounded to 14 significant digits, D74) and writes plot.svg instead of a WPF window (D16). See ATTRIBUTION.md.
// Changed from the solution: its WPF Point and Vector are a small Point struct here; the subject is not reversed, a point on the edge is outside (the solution counts it as inside and lists 11 vertices), and the clip edges are walked as in main_py.py.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;

public struct Point
{
    public double X, Y;
    public Point(double x, double y) { X = x; Y = y; }
    public static Point operator -(Point a, Point b) => new Point(a.X - b.X, a.Y - b.Y);
    public static Point operator +(Point a, Point b) => new Point(a.X + b.X, a.Y + b.Y);
    public static Point operator *(double t, Point a) => new Point(t * a.X, t * a.Y);
}

public static class SutherlandHodgman
{
    private class Edge
    {
        public Edge(Point from, Point to)
        {
            this.From = from;
            this.To = to;
        }

        public readonly Point From;
        public readonly Point To;
    }

    /// <summary>
    /// This clips the subject polygon against the clip polygon (gets the intersection of the two polygons)
    /// </summary>
    public static Point[] GetIntersectedPolygon(Point[] subjectPoly, Point[] clipPoly)
    {
        if (subjectPoly.Length < 3 || clipPoly.Length < 3)
        {
            throw new ArgumentException(string.Format("The polygons passed in must have at least 3 points: subject={0}, clip={1}", subjectPoly.Length.ToString(), clipPoly.Length.ToString()));
        }

        List<Point> outputList = subjectPoly.ToList();

        //	Walk around the clip polygon
        foreach (Edge clipEdge in IterateEdges(clipPoly))
        {
            List<Point> inputList = outputList.ToList();		//	clone it
            outputList.Clear();

            if (inputList.Count == 0)
            {
                //	Sometimes when the polygons don't intersect, this list goes to zero.  Jump out to avoid an index out of range exception
                break;
            }

            Point S = inputList[inputList.Count - 1];

            foreach (Point E in inputList)
            {
                if (IsInside(clipEdge, E))
                {
                    if (!IsInside(clipEdge, S))
                    {
                        Point? point = GetIntersect(S, E, clipEdge.From, clipEdge.To);
                        if (point == null)
                        {
                            throw new ApplicationException("Line segments don't intersect");		//	may be colinear, or may be a bug
                        }
                        else
                        {
                            outputList.Add(point.Value);
                        }
                    }

                    outputList.Add(E);
                }
                else if (IsInside(clipEdge, S))
                {
                    Point? point = GetIntersect(S, E, clipEdge.From, clipEdge.To);
                    if (point == null)
                    {
                        throw new ApplicationException("Line segments don't intersect");		//	may be colinear, or may be a bug
                    }
                    else
                    {
                        outputList.Add(point.Value);
                    }
                }

                S = E;
            }
        }

        //	Exit Function
        return outputList.ToArray();
    }

    /// <summary>
    /// This iterates through the edges of the polygon, each from the previous vertex to the next
    /// </summary>
    private static IEnumerable<Edge> IterateEdges(Point[] polygon)
    {
        for (int cntr = 0; cntr < polygon.Length; cntr++)
        {
            yield return new Edge(polygon[(cntr + polygon.Length - 1) % polygon.Length], polygon[cntr]);
        }
    }

    /// <summary>
    /// Returns the intersection of the two lines (line segments are passed in, but they are treated like infinite lines)
    /// </summary>
    private static Point? GetIntersect(Point line1From, Point line1To, Point line2From, Point line2To)
    {
        Point direction1 = line1To - line1From;
        Point direction2 = line2To - line2From;
        double dotPerp = (direction1.X * direction2.Y) - (direction1.Y * direction2.X);

        // If it's 0, it means the lines are parallel so have infinite intersection points
        if (IsNearZero(dotPerp))
        {
            return null;
        }

        Point c = line2From - line1From;
        double t = (c.X * direction2.Y - c.Y * direction2.X) / dotPerp;

        //	Return the intersection point
        return line1From + (t * direction1);
    }

    private static bool IsInside(Edge edge, Point test)
    {
        bool? isLeft = IsLeftOf(edge, test);
        if (isLeft == null)
        {
            //	a point on the edge is outside (main_py.py's strict test)
            return false;
        }

        return isLeft.Value;
    }

    /// <summary>
    /// Tells if the test point lies on the left side of the edge line
    /// </summary>
    private static bool? IsLeftOf(Edge edge, Point test)
    {
        Point tmp1 = edge.To - edge.From;
        Point tmp2 = test - edge.To;

        double x = (tmp1.X * tmp2.Y) - (tmp1.Y * tmp2.X);		//	dot product of perpendicular?

        if (x < 0)
        {
            return false;
        }
        else if (x > 0)
        {
            return true;
        }
        else
        {
            //	Colinear points;
            return null;
        }
    }

    private static bool IsNearZero(double testValue)
    {
        return Math.Abs(testValue) <= .000000001d;
    }
}

class Program
{
    // 14 significant digits ("E13" rounds the exact value, ties to even), shortest form, ".0" on whole numbers
    static string Fmt(double x)
    {
        var s = double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
            .ToString("R", CultureInfo.InvariantCulture);
        return s.Contains('.') || s.Contains('E') ? s : s + ".0";
    }

    // hundredths as an integer, so every language writes the same text: 116.67
    static string SvgPath(Point[] pts)
    {
        var sb = new StringBuilder();
        for (int i = 0; i < pts.Length; i++)
        {
            long x = (long)Math.Floor(pts[i].X * 100 + 0.5), y = (long)Math.Floor(pts[i].Y * 100 + 0.5);
            sb.Append(i == 0 ? "M " : "L ").Append($"{x / 100}.{x % 100:00} {y / 100}.{y % 100:00} ");
        }
        return sb.Append("Z").ToString();
    }

    static void Main()
    {
        Point[] poly1 = new Point[] { new Point(50, 150), new Point(200, 50), new Point(350, 150), new Point(350, 300), new Point(250, 300), new Point(200, 250), new Point(150, 350), new Point(100, 250), new Point(100, 200) };
        Point[] poly2 = new Point[] { new Point(100, 100), new Point(300, 100), new Point(300, 300), new Point(100, 300) };

        Point[] intersect = SutherlandHodgman.GetIntersectedPolygon(poly1, poly2);

        Console.WriteLine("Clipped polygon:");
        foreach (var p in intersect)
            Console.WriteLine($"({Fmt(p.X)}, {Fmt(p.Y)})");

        var svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n"
            + "<rect width=\"400\" height=\"400\" fill=\"white\"/>\n"
            + "<path d=\"" + SvgPath(poly1) + "\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n"
            + "<path d=\"" + SvgPath(poly2) + "\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n"
            + "<path d=\"" + SvgPath(intersect) + "\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n"
            + "</svg>\n";
        File.WriteAllBytes("plot.svg", new UTF8Encoding(false).GetBytes(svg));
        Console.WriteLine("Wrote plot.svg");
    }
}
