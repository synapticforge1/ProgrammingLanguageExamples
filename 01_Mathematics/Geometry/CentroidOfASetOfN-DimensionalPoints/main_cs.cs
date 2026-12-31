// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.Linq;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

double[] Centroid(double[][] pts)
{
    int n = pts.Length;
    int d = pts[0].Length;
    var ctr = new double[d];
    for (int j = 0; j < d; j++)
    {
        for (int i = 0; i < n; i++)
        {
            ctr[j] += pts[i][j];
        }
        ctr[j] /= n;
    }
    return ctr;
}

// double.ToString() is the shortest round-trip form; ".0" is added to a whole number, like Python's repr
string Fmt(double x)
{
    var s = x.ToString(CultureInfo.InvariantCulture);
    return s.Contains('.') ? s : s + ".0";
}

string Braces(double[] v) => "{" + string.Join(", ", v.Select(Fmt)) + "}";

var sets = new double[][][]
{
    new[] { new[] { 1.0 }, new[] { 2.0 }, new[] { 3.0 } },
    new[] { new[] { 8.0, 2.0 }, new[] { 0.0, 0.0 } },
    new[] { new[] { 5.0, 5.0, 0.0 }, new[] { 10.0, 10.0, 0.0 } },
    new[] { new[] { 1.0, 3.1, 6.5 }, new[] { -2.0, -5.0, 3.4 }, new[] { -7.0, -4.0, 9.0 }, new[] { 2.0, 0.0, 3.0 } },
    new[] { new[] { 0.0, 0.0, 0.0, 0.0, 1.0 }, new[] { 0.0, 0.0, 0.0, 1.0, 0.0 }, new[] { 0.0, 0.0, 1.0, 0.0, 0.0 }, new[] { 0.0, 1.0, 0.0, 0.0, 0.0 } },
};
foreach (var pts in sets)
{
    Console.WriteLine("{" + string.Join(", ", pts.Select(Braces)) + "} => Centroid: " + Braces(Centroid(pts)));
}
