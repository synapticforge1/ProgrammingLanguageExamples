// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for a build without the MathNet.Numerics package. See ATTRIBUTION.md.
// The QR, Inverse and Multiply steps of the original are kept; the matrix functions they need are written out below.
using System;
using System.Globalization;
using System.Linq;

const int degree = 2;
var x = new[] {0.0, 1.0,  2.0,  3.0,  4.0,  5.0,   6.0,   7.0,   8.0,   9.0,  10.0};
var y = new[] {1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0};
var p = Polyfit(x, y, degree); // lowest power first
var s = p.Reverse().Select(d => d.ToString("F1", CultureInfo.InvariantCulture)).ToArray();
Console.WriteLine($"Coefficients (High to Low): [{string.Join(", ", s)}]");
Console.WriteLine($"Equation: {s[0]}x^2 + {s[1]}x + {s[2]}");

static double[] Polyfit(double[] x, double[] y, int degree)
{
    // Vandermonde matrix
    var v = new double[x.Length, degree + 1];
    for (int i = 0; i < x.Length; i++)
        for (int j = 0; j <= degree; j++) v[i, j] = Math.Pow(x[i], j);
    var yv = new double[y.Length, 1];
    for (int i = 0; i < y.Length; i++) yv[i, 0] = y[i];
    // the square upper triangle R of the QR decomposition, then Q from it
    var rInverse = Inverse(QrR(v));
    var q = Multiply(v, rInverse);
    var p = Multiply(rInverse, Multiply(Transpose(q), yv));
    return Enumerable.Range(0, degree + 1).Select(i => p[i, 0]).ToArray();
}

// R of the QR decomposition of a (rows >= columns), by Householder reflections, cut to its square upper triangle
static double[,] QrR(double[,] a)
{
    int m = a.GetLength(0), n = a.GetLength(1);
    var w = (double[,])a.Clone();
    for (int k = 0; k < n; k++)
    {
        double norm = 0;
        for (int i = k; i < m; i++) norm += w[i, k] * w[i, k];
        double alpha = w[k, k] > 0 ? -Math.Sqrt(norm) : Math.Sqrt(norm);
        var u = new double[m];
        for (int i = k; i < m; i++) u[i] = w[i, k];
        u[k] -= alpha;
        double uu = u.Sum(e => e * e);
        if (uu == 0) continue;
        for (int j = k; j < n; j++)
        {
            double dot = 0;
            for (int i = k; i < m; i++) dot += u[i] * w[i, j];
            for (int i = k; i < m; i++) w[i, j] -= 2 * dot / uu * u[i];
        }
    }
    var r = new double[n, n];
    for (int i = 0; i < n; i++)
        for (int j = i; j < n; j++) r[i, j] = w[i, j];
    return r;
}

// the inverse of an upper triangular matrix
static double[,] Inverse(double[,] r)
{
    int n = r.GetLength(0);
    var inv = new double[n, n];
    for (int j = 0; j < n; j++)
        for (int i = j; i >= 0; i--)
        {
            double sum = i == j ? 1 : 0;
            for (int k = i + 1; k <= j; k++) sum -= r[i, k] * inv[k, j];
            inv[i, j] = sum / r[i, i];
        }
    return inv;
}

static double[,] Transpose(double[,] a)
{
    var t = new double[a.GetLength(1), a.GetLength(0)];
    for (int i = 0; i < a.GetLength(0); i++)
        for (int j = 0; j < a.GetLength(1); j++) t[j, i] = a[i, j];
    return t;
}

static double[,] Multiply(double[,] a, double[,] b)
{
    var c = new double[a.GetLength(0), b.GetLength(1)];
    for (int i = 0; i < a.GetLength(0); i++)
        for (int j = 0; j < b.GetLength(1); j++)
            for (int k = 0; k < b.GetLength(0); k++) c[i, j] += a[i, k] * b[k, j];
    return c;
}
