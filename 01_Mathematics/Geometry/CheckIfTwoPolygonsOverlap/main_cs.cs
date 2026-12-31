// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;

Console.OutputEncoding = new System.Text.UTF8Encoding(false);

static double Dot(double[] v1, double[] v2) => v1[0] * v2[0] + v1[1] * v2[1];

static List<double[]> GetAxes(double[][] poly)
{
    var axes = new List<double[]>();
    for (int i = 0; i < poly.Length; i++)
    {
        var v1 = poly[i];
        int j = (i + 1 == poly.Length) ? 0 : i + 1;
        var v2 = poly[j];
        var edge = new double[] { v1[0] - v2[0], v1[1] - v2[1] };
        axes.Add(new double[] { -edge[1], edge[0] });
    }
    return axes;
}

static double[] ProjectOntoAxis(double[][] poly, double[] axis)
{
    double minProj = Dot(axis, poly[0]);
    double maxProj = minProj;
    for (int i = 1; i < poly.Length; i++)
    {
        double p = Dot(axis, poly[i]);
        if (p < minProj) minProj = p;
        else if (p > maxProj) maxProj = p;
    }
    return new double[] { minProj, maxProj };
}

static bool ProjectionsOverlap(double[] proj1, double[] proj2)
{
    if (proj1[1] < proj2[0] || proj2[1] < proj1[0]) return false;
    return true;
}

static bool PolygonsOverlap(double[][] poly1, double[][] poly2)
{
    foreach (var axis in GetAxes(poly1).Concat(GetAxes(poly2)))
    {
        var proj1 = ProjectOntoAxis(poly1, axis);
        var proj2 = ProjectOntoAxis(poly2, axis);
        if (!ProjectionsOverlap(proj1, proj2)) return false;
    }
    return true;
}

static string PolyStr(double[][] poly) =>
    "{" + string.Join(", ", poly.Select(p => "{" + (long)p[0] + ", " + (long)p[1] + "}")) + "}";

static void Report(string n1, double[][] p1, string n2, double[][] p2)
{
    string r = PolygonsOverlap(p1, p2) ? "True" : "False";
    Console.WriteLine($"{n1} = {PolyStr(p1)}, \n{n2} = {PolyStr(p2)} \n=> {n1} and {n2} overlap? {r}\n");
}

double[][] poly1 = { new double[] {0, 0}, new double[] {0, 2}, new double[] {1, 4}, new double[] {2, 2}, new double[] {2, 0} };
double[][] poly2 = { new double[] {4, 0}, new double[] {4, 2}, new double[] {5, 4}, new double[] {6, 2}, new double[] {6, 0} };
double[][] poly3 = { new double[] {1, 0}, new double[] {1, 2}, new double[] {5, 4}, new double[] {9, 2}, new double[] {9, 0} };

Report("poly1", poly1, "poly2", poly2);
Report("poly1", poly1, "poly3", poly3);
Report("poly2", poly2, "poly3", poly3);
