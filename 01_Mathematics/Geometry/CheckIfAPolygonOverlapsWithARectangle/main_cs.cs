// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Output follows main_py.py (the standard, D5): only the printing in Main and PrintPoly differs from the Rosetta Code solution.
using System;

class Program
{
    struct Vector2
    {
        public double X;
        public double Y;

        public Vector2(double x, double y)
        {
            X = x;
            Y = y;
        }
    }

    struct Projection
    {
        public double Min;
        public double Max;

        public Projection(double min, double max)
        {
            Min = min;
            Max = max;
        }
    }

    struct Rectangle
    {
        public double X;
        public double Y;
        public double W;
        public double H;

        public Rectangle(double x, double y, double w, double h)
        {
            X = x;
            Y = y;
            W = w;
            H = h;
        }
    }

    static double Dot(Vector2 v1, Vector2 v2)
    {
        return v1.X * v2.X + v1.Y * v2.Y;
    }

    static void GetAxes(double[,] poly, int len, Vector2[] axes)
    {
        for (int i = 0; i < len; ++i)
        {
            Vector2 vector1 = new Vector2(poly[i, 0], poly[i, 1]);

            int j = (i + 1 == len) ? 0 : i + 1;

            Vector2 vector2 = new Vector2(poly[j, 0], poly[j, 1]);

            Vector2 edge = new Vector2(
                vector1.X - vector2.X,
                vector1.Y - vector2.Y
            );

            axes[i] = new Vector2(
                -edge.Y,
                edge.X
            );
        }
    }

    static Projection ProjectOntoAxis(
        double[,] poly,
        int len,
        Vector2 axis)
    {
        Vector2 vector0 = new Vector2(poly[0, 0], poly[0, 1]);

        double min = Dot(axis, vector0);
        double max = min;

        for (int i = 1; i < len; ++i)
        {
            Vector2 vector = new Vector2(
                poly[i, 0],
                poly[i, 1]
            );

            double p = Dot(axis, vector);

            if (p < min)
            {
                min = p;
            }
            else if (p > max)
            {
                max = p;
            }
        }

        return new Projection(min, max);
    }

    static bool ProjectionsOverlap(
        Projection proj1,
        Projection proj2)
    {
        if (proj1.Max < proj2.Min)
            return false;

        if (proj2.Max < proj1.Min)
            return false;

        return true;
    }

    static void RectToPolygon(
        Rectangle r,
        double[,] poly)
    {
        poly[0, 0] = r.X;
        poly[0, 1] = r.Y;

        poly[1, 0] = r.X;
        poly[1, 1] = r.Y + r.H;

        poly[2, 0] = r.X + r.W;
        poly[2, 1] = r.Y + r.H;

        poly[3, 0] = r.X + r.W;
        poly[3, 1] = r.Y;
    }

    static bool PolygonOverlapsRect(
        double[,] poly1,
        int len1,
        Rectangle rect)
    {
        int len2 = 4;

        Vector2[] axes1 = new Vector2[len1];
        Vector2[] axes2 = new Vector2[len2];

        Projection proj1;
        Projection proj2;

        // Convert rectangle struct into polygon form.
        double[,] poly2 = new double[len2, 2];

        RectToPolygon(rect, poly2);

        GetAxes(poly1, len1, axes1);
        GetAxes(poly2, len2, axes2);

        // Test all axes from polygon 1.
        for (int i = 0; i < len1; ++i)
        {
            Vector2 axis = axes1[i];

            proj1 = ProjectOntoAxis(
                poly1,
                len1,
                axis
            );

            proj2 = ProjectOntoAxis(
                poly2,
                len2,
                axis
            );

            if (!ProjectionsOverlap(proj1, proj2))
                return false;
        }

        // Test all axes from rectangle.
        for (int i = 0; i < len2; ++i)
        {
            Vector2 axis = axes2[i];

            proj1 = ProjectOntoAxis(
                poly1,
                len1,
                axis
            );

            proj2 = ProjectOntoAxis(
                poly2,
                len2,
                axis
            );

            if (!ProjectionsOverlap(proj1, proj2))
                return false;
        }

        return true;
    }

    static void PrintPoly(double[,] poly, int len)
    {
        Console.Write("{ ");

        for (int i = 0; i < len; ++i)
        {
            Console.Write("{");

            for (int j = 0; j < 2; ++j)
            {
                Console.Write(poly[i, j].ToString("G"));

                if (j == 0)
                    Console.Write(", ");
            }

            Console.Write("}");

            if (i < len - 1)
                Console.Write(", ");
        }

        Console.Write(" }");
    }

    static string PyBool(bool b)
    {
        return b ? "True" : "False";
    }

    static void Main()
    {
        double[,] poly =
        {
            { 0, 0 },
            { 0, 2 },
            { 1, 4 },
            { 2, 2 },
            { 2, 0 }
        };

        double[,] poly2 = new double[4, 2];

        Rectangle rect1 = new Rectangle(4, 0, 2, 2);
        Rectangle rect2 = new Rectangle(1, 0, 8, 2);

        Console.Write("poly = ");
        PrintPoly(poly, 5);
        Console.Write(",   rect1 = ");
        RectToPolygon(rect1, poly2);
        PrintPoly(poly2, 4);
        Console.WriteLine("   =>   poly and rect1 overlap? " + PyBool(PolygonOverlapsRect(poly, 5, rect1)));

        Console.Write("poly = ");
        PrintPoly(poly, 5);
        Console.Write(",   rect2 = ");
        RectToPolygon(rect2, poly2);
        PrintPoly(poly2, 4);
        Console.WriteLine("   =>   poly and rect2 overlap? " + PyBool(PolygonOverlapsRect(poly, 5, rect2)));
    }
}
