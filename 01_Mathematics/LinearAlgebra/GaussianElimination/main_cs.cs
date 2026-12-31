// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (the Rosetta Code C# solution uses a different elimination, whose last digits differ, so every language follows main_py.py). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.
using System;
using System.Globalization;
using System.Linq;

double[][] A = {
    new[] {1.00, 0.00, 0.00, 0.00, 0.00, 0.00},
    new[] {1.00, 0.63, 0.39, 0.25, 0.16, 0.10},
    new[] {1.00, 1.26, 1.58, 1.98, 2.49, 3.13},
    new[] {1.00, 1.88, 3.55, 6.70, 12.62, 23.80},
    new[] {1.00, 2.51, 6.32, 15.88, 39.90, 100.28},
    new[] {1.00, 3.14, 9.87, 31.01, 97.41, 306.02}
};
double[] b = {-0.01, 0.61, 0.91, 0.99, 0.60, 0.02};
int[] idx = Ludcmp(A);
if (idx != null)
{
    Lubksb(A, idx, b);
    Console.WriteLine("[" + string.Join(", ", b.Select(Fmt)) + "]");
}

// 14 significant digits (D74), shortest form, ".0" on whole numbers: "E13" rounds the exact value, ties to even
static string Fmt(double x)
{
    var s = double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
        .ToString("R", CultureInfo.InvariantCulture);
    return s.Contains('.') || s.Contains('E') ? s : s + ".0";
}

// Lower Upper Decomposition (in place); null for a singular matrix
static int[] Ludcmp(double[][] A)
{
    int n = A.Length;
    var idx = new int[n]; // Output vector with row permutations from partial pivoting
    var vv = new double[n]; // Scaling information
    for (int i = 0; i < n; i++)
    {
        double max = 0;
        for (int j = 0; j < n; j++)
        {
            double temp = Math.Abs(A[i][j]);
            if (temp > max) max = temp;
        }
        if (max == 0) return null; // Singular Matrix!
        vv[i] = 1 / max; // Scaling
    }
    double tiny = 1e-20; // in case pivot element is zero
    for (int i = 0; ; i++)
    {
        for (int j = 0; j < i; j++)
        {
            double sum = A[j][i];
            for (int k = 0; k < j; k++) sum -= A[j][k] * A[k][i];
            A[j][i] = sum;
        }
        int jmax = 0;
        double max = 0;
        for (int j = i; j < n; j++)
        {
            double sum = A[j][i];
            for (int k = 0; k < i; k++) sum -= A[j][k] * A[k][i];
            A[j][i] = sum;
            double temp = vv[j] * Math.Abs(sum);
            if (temp >= max)
            {
                max = temp;
                jmax = j;
            }
        }
        if (i <= jmax)
        {
            for (int j = 0; j < n; j++)
            {
                double temp = A[jmax][j];
                A[jmax][j] = A[i][j];
                A[i][j] = temp;
            }
            vv[jmax] = vv[i];
        }
        idx[i] = jmax;
        if (i == n - 1) break;
        double t = A[i][i];
        if (t == 0) A[i][i] = t = tiny;
        t = 1 / t;
        for (int j = i + 1; j < n; j++) A[j][i] *= t;
    }
    return idx;
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
static void Lubksb(double[][] A, int[] idx, double[] b)
{
    int n = idx.Length;
    int ii = -1;
    for (int i = 0; i < n; i++)
    {
        int ix = idx[i];
        double sum = b[ix];
        b[ix] = b[i];
        if (ii > -1)
        {
            for (int j = ii; j < i; j++) sum -= A[i][j] * b[j];
        }
        else if (sum != 0)
        {
            ii = i;
        }
        b[i] = sum;
    }
    for (int i = n - 1; i >= 0; i--)
    {
        double sum = b[i];
        for (int j = i + 1; j < n; j++) sum -= A[i][j] * b[j];
        b[i] = sum / A[i][i];
    }
}
