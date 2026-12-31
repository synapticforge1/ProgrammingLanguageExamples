// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Transliterated from main_py.py (the Rosetta Code C# solution calls MathNet.Numerics, so the Householder algorithm is written out). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.Linq;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

double[][] Zeros(int m, int n) => Enumerable.Range(0, m).Select(_ => new double[n]).ToArray();

double[][] Eye(int n)
{
    var a = Zeros(n, n);
    for (int i = 0; i < n; i++) a[i][i] = 1.0;
    return a;
}

double[][] MatMul(double[][] a, double[][] b)
{
    var c = Zeros(a.Length, b[0].Length);
    for (int i = 0; i < a.Length; i++)
        for (int j = 0; j < b[0].Length; j++)
            for (int k = 0; k < b.Length; k++)
                c[i][j] += a[i][k] * b[k][j];
    return c;
}

// H = I - 2/(v^T v) v v^T, with v = a / (a0 + sign(a0) |a|) and v0 = 1
double[][] MakeHouseholder(double[] a)
{
    double s = 0.0;
    foreach (var x in a) s += x * x;
    double norm = Math.Sqrt(s);
    double d = a[0] + (a[0] >= 0 ? norm : -norm);
    var v = a.Select(x => x / d).ToArray();
    v[0] = 1.0;
    double vv = 0.0;
    foreach (var x in v) vv += x * x;
    var h = Eye(a.Length);
    for (int i = 0; i < a.Length; i++)
        for (int j = 0; j < a.Length; j++)
            h[i][j] -= (2 / vv) * v[i] * v[j];
    return h;
}

(double[][] Q, double[][] R) Qr(double[][] a)
{
    int m = a.Length, n = a[0].Length;
    var q = Eye(m);
    for (int i = 0; i < n - (m == n ? 1 : 0); i++)
    {
        var h = Eye(m);
        int ii = i;
        var sub = MakeHouseholder(Enumerable.Range(i, m - i).Select(r => a[r][ii]).ToArray());
        for (int r = 0; r < m - i; r++)
            for (int c = 0; c < m - i; c++)
                h[i + r][i + c] = sub[r][c];
        q = MatMul(q, h);
        a = MatMul(h, a);
    }
    return (q, a);
}

double[] Lsqr(double[][] a, double[] b)
{
    var (q, r) = Qr(a);
    int n = r[0].Length;
    var qtb = new double[n];
    for (int i = 0; i < n; i++)
    {
        double s = 0.0;
        for (int k = 0; k < q.Length; k++) s += q[k][i] * b[k];
        qtb[i] = s;
    }
    var x = new double[n];
    for (int i = n - 1; i >= 0; i--)
    {
        double s = 0.0;
        for (int j = i + 1; j < n; j++) s += r[i][j] * x[j];
        x[i] = (qtb[i] - s) / r[i][i];
    }
    return x;
}

double[] Polyfit(double[] x, double[] y, int n)
{
    var a = Zeros(x.Length, n + 1);
    for (int i = 0; i < x.Length; i++)
    {
        double p = 1.0;
        for (int j = 0; j <= n; j++)
        {
            a[i][j] = p;
            p *= x[i];
        }
    }
    return Lsqr(a, y);
}

// Python repr of round(x, 6); -0.0 shows as 0.0
string Fmt(double x)
{
    var s = x.ToString("F6", CultureInfo.InvariantCulture);
    while (s.EndsWith("0") && !s.EndsWith(".0")) s = s.Substring(0, s.Length - 1);
    return s == "-0.0" ? "0.0" : s;
}

void Show(double[][] m)
{
    foreach (var row in m) Console.WriteLine("[" + string.Join(" ", row.Select(Fmt)) + "]");
}

var A = new double[][] {
    new double[] { 12, -51, 4 },
    new double[] { 6, 167, -68 },
    new double[] { -4, 24, -41 },
};
var (Q, R) = Qr(A);
Console.WriteLine("q:");
Show(Q);
Console.WriteLine("r:");
Show(R);

var xs = new double[] { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 };
var ys = new double[] { 1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321 };
Console.WriteLine("\npolyfit:");
Show(new[] { Polyfit(xs, ys, 2) });
