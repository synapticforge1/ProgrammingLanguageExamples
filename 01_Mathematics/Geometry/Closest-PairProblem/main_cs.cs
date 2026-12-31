// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (the Rosetta Code C# solution is a divide-and-conquer search over random float points, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
long state = 1;
double Coord()
{
    state = state * 48271 % 2147483647;
    return (double)(state % 100000000) / 1e6;
}

const int n = 20000;
var points = new List<XY>();
for (int i = 0; i < n; i++)
{
    double x = Coord();
    double y = Coord();
    points.Add(new XY(x, y));
}
var r = Closest.ClosestPair(points);
if (r != null)
{
    var ci = CultureInfo.InvariantCulture;
    Console.WriteLine(string.Format(ci, "Point 1: {{X: {0:F6}, Y: {1:F6}}}", r[0].X, r[0].Y));
    Console.WriteLine(string.Format(ci, "Point 2: {{X: {0:F6}, Y: {1:F6}}}", r[1].X, r[1].Y));
    Console.WriteLine(string.Format(ci, "Distance: {0:F10}", Closest.Distance(r[0], r[1])));
}

class XY
{
    public readonly double X, Y;
    public long Key;
    public XY(double x, double y) { X = x; Y = y; }
}

static class Closest
{
    public static double Distance(XY p1, XY p2)
    {
        double dx = p2.X - p1.X, dy = p2.Y - p1.Y;
        return Math.Sqrt(dx * dx + dy * dy);
    }

    public static XY[]? ClosestPair(List<XY> input)
    {
        if (input.Count < 2) throw new ArgumentException("2 points required");
        var s = new List<XY>(input);
        const double scale = 100.0;
        double dxi = 0.0;
        for (long j = 1; ; j++)
        {
            int rp = (int)(j % s.Count);
            XY xi = s[rp];
            dxi = 2 * scale;
            for (int p = 0; p < s.Count; p++)
            {
                if (p != rp)
                {
                    double dq = Distance(xi, s[p]);
                    if (dq < dxi) dxi = dq;
                }
            }
            double invB = 3 / dxi;
            long mx = (long)(scale * invB) + 1;
            var hm = new Dictionary<long, int>();
            foreach (var p in s)
            {
                long key = (long)(p.X * invB) * mx + (long)(p.Y * invB);
                p.Key = key;
                hm[key] = hm.GetValueOrDefault(key) + 1;
            }
            var s2 = new List<XY>();
            long[] nx = { -mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1 };
            foreach (var p in s)
            {
                int nn = 0;
                foreach (long ofs in nx)
                {
                    nn += hm.GetValueOrDefault(p.Key + ofs);
                    if (nn > 1)
                    {
                        s2.Add(p);
                        break;
                    }
                }
            }
            if (s2.Count == 0) break;
            s = s2;
        }
        double invB2 = 1 / dxi;
        long mx2 = (long)(scale * invB2) + 1;
        var hm2 = new Dictionary<long, List<int>>();
        for (int i = 0; i < s.Count; i++)
        {
            var p = s[i];
            long key = (long)(p.X * invB2) * mx2 + (long)(p.Y * invB2);
            p.Key = key;
            if (!hm2.TryGetValue(key, out var cell)) hm2[key] = cell = new List<int>();
            cell.Add(i);
        }
        double min = scale * 2;
        XY[]? best = null;
        long[] nx2 = { -mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1 };
        for (int ip = 0; ip < s.Count; ip++)
        {
            var p = s[ip];
            foreach (long ofs in nx2)
            {
                if (!hm2.TryGetValue(p.Key + ofs, out var cell)) continue;
                foreach (int iq in cell)
                {
                    if (ip != iq)
                    {
                        double d1 = Distance(p, s[iq]);
                        if (d1 < min)
                        {
                            min = d1;
                            best = new[] { p, s[iq] };
                        }
                    }
                }
            }
        }
        return best;
    }
}
