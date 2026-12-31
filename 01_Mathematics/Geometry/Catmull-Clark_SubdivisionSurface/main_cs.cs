// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

// 14 significant digits ("E13" rounds the exact value, ties to even, D74), shortest form, ".0" on whole numbers; zero prints as 0.0
static string Fmt(double x)
{
    if (x == 0) return "0.0";
    var s = double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
        .ToString("R", CultureInfo.InvariantCulture);
    return s.Contains('.') || s.Contains('E') ? s : s + ".0";
}

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
static (double[][], int[][]) Subdivide(double[][] pts, int[][] faces)
{
    int np = pts.Length, nf = faces.Length;

    // face point: average of the face's points
    var fp = new double[nf][];
    for (int f = 0; f < nf; f++)
    {
        fp[f] = new double[3];
        for (int j = 0; j < 3; j++)
        {
            double s = 0.0;
            for (int k = 0; k < 4; k++) s += pts[faces[f][k]][j];
            fp[f][j] = s / 4;
        }
    }

    // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    var keys = new int[4 * nf];
    int nk = 0;
    for (int f = 0; f < nf; f++)
        for (int k = 0; k < 4; k++)
        {
            int a = faces[f][k], b = faces[f][(k + 1) % 4];
            keys[nk++] = (Math.Min(a, b) * 1000 + Math.Max(a, b)) * 1000 + f;
        }
    Array.Sort(keys);
    var elo = new int[nk];
    var ehi = new int[nk];
    var ef1 = new int[nk];
    var ef2 = new int[nk];
    var ec = new double[nk][];
    var ep = new double[nk][];
    int ne = 0;
    for (int i = 0; i < nk;)
    {
        elo[ne] = keys[i] / 1000000;
        ehi[ne] = keys[i] / 1000 % 1000;
        ef1[ne] = keys[i] % 1000;
        if (i + 1 < nk && keys[i + 1] / 1000 == keys[i] / 1000)
        {
            ef2[ne] = keys[i + 1] % 1000;
            i += 2;
        }
        else
        {
            ef2[ne] = -1;
            i += 1;
        }
        int f2 = ef2[ne] < 0 ? ef1[ne] : ef2[ne];
        ec[ne] = new double[3];
        ep[ne] = new double[3];
        for (int j = 0; j < 3; j++)
        {
            double s = pts[elo[ne]][j] + pts[ehi[ne]][j];
            ec[ne][j] = s / 2;
            double t = fp[ef1[ne]][j] + fp[f2][j];
            double cfp = t / 2;
            double u = ec[ne][j] + cfp;
            ep[ne][j] = u / 2;
        }
        ne++;
    }

    // sums of the face points and of the edge centers around each point
    var tf = new double[np][];
    var te = new double[np][];
    for (int v = 0; v < np; v++) { tf[v] = new double[3]; te[v] = new double[3]; }
    var cf = new int[np];
    var ce = new int[np];
    for (int f = 0; f < nf; f++)
        for (int k = 0; k < 4; k++)
        {
            int v = faces[f][k];
            for (int j = 0; j < 3; j++) tf[v][j] = tf[v][j] + fp[f][j];
            cf[v]++;
        }
    for (int e = 0; e < ne; e++)
        foreach (int v in new[] { elo[e], ehi[e] })
        {
            for (int j = 0; j < 3; j++) te[v][j] = te[v][j] + ec[e][j];
            ce[v]++;
        }

    // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    var newP = new double[np + nf + ne][];
    for (int v = 0; v < np; v++)
    {
        double n = cf[v];
        double m1 = (n - 3.0) / n, m2 = 1.0 / n, m3 = 2.0 / n;
        newP[v] = new double[3];
        for (int j = 0; j < 3; j++)
        {
            double afp = tf[v][j] / cf[v];
            double ame = te[v][j] / ce[v];
            double p1 = pts[v][j] * m1;
            double p2 = afp * m2;
            double p3 = ame * m3;
            double p4 = p1 + p2;
            newP[v][j] = p4 + p3;
        }
    }
    for (int f = 0; f < nf; f++) newP[np + f] = fp[f];
    for (int e = 0; e < ne; e++) newP[np + nf + e] = ep[e];

    // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    var newF = new int[4 * nf][];
    for (int f = 0; f < nf; f++)
    {
        var q = new int[4];
        var ed = new int[4];
        for (int k = 0; k < 4; k++)
        {
            int a = faces[f][k], b = faces[f][(k + 1) % 4];
            int lo = Math.Min(a, b), hi = Math.Max(a, b);
            q[k] = a;
            ed[k] = -1;
            for (int e = 0; e < ne; e++)
                if (elo[e] == lo && ehi[e] == hi) { ed[k] = np + nf + e; break; }
        }
        for (int k = 0; k < 4; k++)
            newF[4 * f + k] = new[] { q[k], ed[k], np + f, ed[(k + 3) % 4] };
    }
    return (newP, newF);
}

var points = new double[][]
{
    new[] { -1.0, 1.0, 1.0 }, new[] { -1.0, -1.0, 1.0 }, new[] { 1.0, -1.0, 1.0 }, new[] { 1.0, 1.0, 1.0 },
    new[] { 1.0, -1.0, -1.0 }, new[] { 1.0, 1.0, -1.0 }, new[] { -1.0, -1.0, -1.0 }, new[] { -1.0, 1.0, -1.0 }
};
var faceList = new int[][]
{
    new[] { 0, 1, 2, 3 }, new[] { 3, 2, 4, 5 }, new[] { 5, 4, 6, 7 }, new[] { 7, 0, 3, 5 }, new[] { 7, 6, 1, 0 }, new[] { 6, 1, 2, 4 }
};
var sb = new StringBuilder();
sb.Append("Catmull-Clark subdivision of a cube, 2 iterations\n");
for (int i = 0; i < 2; i++)
{
    (points, faceList) = Subdivide(points, faceList);
    sb.Append($"iteration {i + 1}: {points.Length} points, {faceList.Length} faces\n");
}
sb.Append("points\n");
for (int i = 0; i < points.Length; i++)
    sb.Append($"{i} {Fmt(points[i][0])} {Fmt(points[i][1])} {Fmt(points[i][2])}\n");
sb.Append("faces\n");
for (int i = 0; i < faceList.Length; i++)
    sb.Append($"{i} {faceList[i][0]} {faceList[i][1]} {faceList[i][2]} {faceList[i][3]}\n");
Console.Write(sb.ToString());
