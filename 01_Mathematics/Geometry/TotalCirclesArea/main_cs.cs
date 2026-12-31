// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (the Rosetta Code C# solution uses a different method and prints a different result, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are rounded to 14 significant digits (Fmt).
using System;
using System.Collections.Generic;
using System.Globalization;

class Program
{
    record Circle(double X, double Y, double R);

    // 14 significant digits ("E13" rounds the exact value, ties to even), shortest form, ".0" on whole numbers
    static string Fmt(double x)
    {
        var s = double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
            .ToString("R", CultureInfo.InvariantCulture);
        return s.Contains('.') || s.Contains('E') ? s : s + ".0";
    }

    // Van der Corput sequence, term n in the given base
    static double Vdc(long n, int b)
    {
        double v = 0.0, denom = 1.0;
        while (n > 0)
        {
            denom *= b;
            long rem = n % b;
            n /= b;
            v += rem / denom;
        }
        return v;
    }

    static double[] BoundingBox(List<Circle> cs)
    {
        double minx = double.PositiveInfinity, maxx = double.NegativeInfinity;
        double miny = double.PositiveInfinity, maxy = double.NegativeInfinity;
        foreach (var c in cs)
        {
            minx = Math.Min(minx, c.X - c.R);
            maxx = Math.Max(maxx, c.X + c.R);
            miny = Math.Min(miny, c.Y - c.R);
            maxy = Math.Max(maxy, c.Y + c.R);
        }
        return new[] { minx, maxx, miny, maxy };
    }

    static bool CircleIsInCircle(Circle c1, Circle c2)
    {
        double dx = c2.X - c1.X;
        double dy = c2.Y - c1.Y;
        return dx * dx + dy * dy <= (c1.R - c2.R) * (c1.R - c2.R);
    }

    static void RemoveCoveredCircles(List<Circle> cs)
    {
        for (int i = 0; i < cs.Count; i++)
            for (int j = cs.Count - 1; j > i; j--)
                if (CircleIsInCircle(cs[i], cs[j]))
                    cs.RemoveAt(j);
    }

    static void Main()
    {
        var circles = new List<Circle>
        {
            new Circle(1.6417233788, 1.6121789534, 0.0848270516),
            new Circle(-1.4944608174, 1.2077959613, 1.1039549836),
            new Circle(0.6110294452, -0.6907087527, 0.9089162485),
            new Circle(0.3844862411, 0.2923344616, 0.2375743054),
            new Circle(-0.2495892950, -0.3832854473, 1.0845181219),
            new Circle(1.7813504266, 1.6178237031, 0.8162655711),
            new Circle(-0.1985249206, -0.8343333301, 0.0538864941),
            new Circle(-1.7011985145, -0.1263820964, 0.4776976918),
            new Circle(-0.4319462812, 1.4104420482, 0.7886291537),
            new Circle(0.2178372997, -0.9499557344, 0.0357871187),
            new Circle(-0.6294854565, -1.3078893852, 0.7653357688),
            new Circle(1.7952608455, 0.6281269104, 0.2727652452),
            new Circle(1.4168575317, 1.0683357171, 1.1016025378),
            new Circle(1.4637371396, 0.9463877418, 1.1846214562),
            new Circle(-0.5263668798, 1.7315156631, 1.4428514068),
            new Circle(-1.2197352481, 0.9144146579, 1.0727263474),
            new Circle(-0.1389358881, 0.1092805780, 0.7350208828),
            new Circle(1.5293954595, 0.0030278255, 1.2472867347),
            new Circle(-0.5258728625, 1.3782633069, 1.3495508831),
            new Circle(-0.1403562064, 0.2437382535, 1.3804956588),
            new Circle(0.8055826339, -0.0482092025, 0.3327165165),
            new Circle(-0.6311979224, 0.7184578971, 0.2491045282),
            new Circle(1.4685857879, -0.8347049536, 1.3670667538),
            new Circle(-0.6855727502, 1.6465021616, 1.0593087096),
            new Circle(0.0152957411, 0.0638919221, 0.9771215985)
        };
        circles.Sort((a, b) => b.R.CompareTo(a.R));

        Console.WriteLine($"Originally {circles.Count} circles");
        var bb = BoundingBox(circles);
        Console.WriteLine($"Bounding box: ({Fmt(bb[0])}, {Fmt(bb[1])}, {Fmt(bb[2])}, {Fmt(bb[3])})");
        RemoveCoveredCircles(circles);
        Console.WriteLine($"  down to {circles.Count}  due to some being wholly covered by others");

        bb = BoundingBox(circles);
        double minx = bb[0], maxx = bb[1], miny = bb[2], maxy = bb[3];
        var circles2 = new List<Circle>();
        foreach (var c in circles) circles2.Add(new Circle(c.X - minx, c.Y - miny, c.R * c.R));
        double scalex = maxx - minx, scaley = maxy - miny;
        long pcount = 0, inside = 0;
        string last = "";

        while (true)
        {
            pcount++;
            double px = Vdc(pcount - 1, 2) * scalex;
            double py = Vdc(pcount - 1, 3) * scaley;
            foreach (var c in circles2)
            {
                double dx = px - c.X;
                double dy = py - c.Y;
                if (dx * dx + dy * dy <= c.R)
                {
                    inside++;
                    break;
                }
            }
            if (pcount % 100000 == 0)
            {
                double area = ((double)inside / (double)pcount) * scalex * scaley;
                Console.WriteLine($"Points: {pcount,8}, Area estimate: {Fmt(area)}");
                string cur = area.ToString("F4", CultureInfo.InvariantCulture);
                if (cur == last) break;
                last = cur;
            }
        }

        Console.WriteLine($"The value has settled to {last}");
    }
}
