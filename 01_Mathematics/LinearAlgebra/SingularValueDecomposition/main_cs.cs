// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One-sided Jacobi method, needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74).
using System;
using System.Globalization;
using System.Linq;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

// 14 significant digits ("E13" rounds the exact value, ties to even), shortest form, ".0" on whole numbers
static string Fmt(double x)
{
    var s = double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
        .ToString("R", CultureInfo.InvariantCulture);
    return s.Contains('.') || s.Contains('E') ? s : s + ".0";
}

static string RowText(double[] r) => "[" + string.Join(", ", r.Select(Fmt)) + "]";

static double[][] Zeros(int r, int c) => Enumerable.Range(0, r).Select(_ => new double[c]).ToArray();

// a = u * diag(sigma) * vt
static (double[][] u, double[] sigma, double[][] vt) Svd(double[][] a)
{
    int m = a.Length, n = a[0].Length;
    var w = a.Select(r => (double[])r.Clone()).ToArray();
    var v = Zeros(n, n);
    for (int i = 0; i < n; i++) v[i][i] = 1.0;
    for (int sweep = 0; sweep < 100; sweep++)
    {
        double off = 0.0;
        for (int p = 0; p < n - 1; p++)
        {
            for (int q = p + 1; q < n; q++)
            {
                double alpha = 0.0, beta = 0.0, gamma = 0.0;
                for (int i = 0; i < m; i++)
                {
                    alpha += w[i][p] * w[i][p];
                    beta += w[i][q] * w[i][q];
                    gamma += w[i][p] * w[i][q];
                }
                off = Math.Max(off, Math.Abs(gamma));
                if (alpha == 0.0 || beta == 0.0 || Math.Abs(gamma) <= 1e-14 * Math.Sqrt(alpha * beta)) continue;
                double zeta = (beta - alpha) / (2.0 * gamma);
                double t = Math.CopySign(1.0 / (Math.Abs(zeta) + Math.Sqrt(1.0 + zeta * zeta)), zeta);
                double c = 1.0 / Math.Sqrt(1.0 + t * t);
                double s = c * t;
                for (int i = 0; i < m; i++)
                {
                    double wp = w[i][p], wq = w[i][q];
                    w[i][p] = c * wp - s * wq;
                    w[i][q] = s * wp + c * wq;
                }
                for (int i = 0; i < n; i++)
                {
                    double vp = v[i][p], vq = v[i][q];
                    v[i][p] = c * vp - s * vq;
                    v[i][q] = s * vp + c * vq;
                }
            }
        }
        if (off < 1e-13) break;
    }
    var sg = new double[n];
    var uu = Zeros(m, n);
    for (int j = 0; j < n; j++)
    {
        double norm = 0.0;
        for (int i = 0; i < m; i++) norm += w[i][j] * w[i][j];
        sg[j] = Math.Sqrt(norm);
        if (sg[j] > 0.0)
            for (int i = 0; i < m; i++) uu[i][j] = w[i][j] / sg[j];
    }
    var order = Enumerable.Range(0, n).OrderByDescending(j => sg[j]).ToArray();   // stable
    var u = Zeros(m, n);
    var vt = Zeros(n, n);
    var sigma = new double[n];
    for (int nj = 0; nj < n; nj++)
    {
        int oj = order[nj];
        sigma[nj] = sg[oj];
        for (int i = 0; i < m; i++) u[i][nj] = uu[i][oj];
        for (int i = 0; i < n; i++) vt[nj][i] = v[i][oj];
    }
    for (int j = 0; j < n; j++)
    {
        double first = 0.0;
        for (int i = 0; i < m; i++)
            if (Math.Abs(u[i][j]) > 1e-9) { first = u[i][j]; break; }
        if (first < 0.0)
        {
            for (int i = 0; i < m; i++) u[i][j] = -u[i][j];
            for (int i = 0; i < n; i++) vt[j][i] = -vt[j][i];
        }
    }
    return (u, sigma, vt);
}

var data = new double[][][]
{
    new[] { new[] { 3.0, 0.0 }, new[] { 4.0, 5.0 } },
    new[] { new[] { 1.0, 2.0 }, new[] { 4.0, 5.0 }, new[] { 5.0, 3.0 } },
};
for (int idx = 0; idx < data.Length; idx++)
{
    var a = data[idx];
    int m = a.Length, n = a[0].Length;
    var (u, sigma, vt) = Svd(a);
    if (idx > 0) Console.WriteLine();
    Console.WriteLine($"A ({m} x {n}):");
    foreach (var r in a) Console.WriteLine(RowText(r));
    Console.WriteLine("\nU Factor:");
    foreach (var r in u) Console.WriteLine(RowText(r));
    Console.WriteLine("\nSingular Values:");
    Console.WriteLine(RowText(sigma));
    Console.WriteLine("\nVT Factor:");
    foreach (var r in vt) Console.WriteLine(RowText(r));
    double err = 0.0;
    for (int i = 0; i < m; i++)
        for (int j = 0; j < n; j++)
        {
            double sum = 0.0;
            for (int k = 0; k < n; k++) sum += u[i][k] * sigma[k] * vt[k][j];
            err = Math.Max(err, Math.Abs(sum - a[i][j]));
        }
    Console.WriteLine("\nU * Sigma * VT reproduces A: " + (err < 1e-12 ? "yes" : "no"));
}
