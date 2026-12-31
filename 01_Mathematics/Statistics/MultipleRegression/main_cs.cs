// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for a build without packages. See ATTRIBUTION.md.
// The RC code calls MultipleRegression.QR of MathNet.Numerics; QR below does the same with Householder reflections.
// The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
using System.Globalization;

var col = new double[] { 1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63, 1.65,
    1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83 };
var X = OfColumns([.. col.Select(v => 1.0)], col, [.. col.Select(v => v * v)]);
var y = new double[] { 52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93,
    61.29, 63.11, 64.47, 66.28, 68.10, 69.92, 72.19, 74.46 };
var β = QR(X, y);
// Note (.NET): number formats follow the system's language (0,500 on a German one), so the invariant culture fixes the decimal point.
Console.WriteLine("[" + string.Join(" ", β.Select(b => b.ToString("F4", CultureInfo.InvariantCulture))) + "]");

static double[,] OfColumns(params double[][] columns)
{
    var m = new double[columns[0].Length, columns.Length];
    for (int j = 0; j < columns.Length; j++)
        for (int i = 0; i < columns[j].Length; i++) m[i, j] = columns[j][i];
    return m;
}

// Least squares solution of x * beta = y: reduce x to R with Householder reflections, apply them to y, substitute back.
static double[] QR(double[,] x, double[] y)
{
    var r = (double[,])x.Clone();
    var qty = (double[])y.Clone();
    int m = r.GetLength(0), n = r.GetLength(1);
    for (int k = 0; k < n; k++)
    {
        double norm = 0;
        for (int i = k; i < m; i++) norm += r[i, k] * r[i, k];
        norm = Math.Sqrt(norm);
        if (norm == 0) throw new InvalidOperationException("The columns are linearly dependent");
        var v = new double[m];
        for (int i = k; i < m; i++) v[i] = r[i, k];
        v[k] += r[k, k] < 0 ? -norm : norm;
        double vv = 0;
        for (int i = k; i < m; i++) vv += v[i] * v[i];
        for (int j = k; j < n; j++)
        {
            double dot = 0;
            for (int i = k; i < m; i++) dot += v[i] * r[i, j];
            for (int i = k; i < m; i++) r[i, j] -= 2 * dot / vv * v[i];
        }
        double doty = 0;
        for (int i = k; i < m; i++) doty += v[i] * qty[i];
        for (int i = k; i < m; i++) qty[i] -= 2 * doty / vv * v[i];
    }
    var beta = new double[n];
    for (int i = n - 1; i >= 0; i--)
    {
        beta[i] = qty[i];
        for (int j = i + 1; j < n; j++) beta[i] -= r[i, j] * beta[j];
        beta[i] /= r[i, i];
    }
    return beta;
}
