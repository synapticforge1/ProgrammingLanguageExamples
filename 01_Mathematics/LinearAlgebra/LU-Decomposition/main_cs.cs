// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.Linq;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

static double[][] Zeros(int r, int c) => Enumerable.Range(0, r).Select(_ => new double[c]).ToArray();

static double[][] MatrixMultiply(double[][] a, double[][] b)
{
    int rows1 = a.Length, cols1 = a[0].Length, rows2 = b.Length, cols2 = b[0].Length;
    if (cols1 != rows2) throw new ArgumentException("Matrix dimensions do not match for multiplication");
    var result = Zeros(rows1, cols2);
    for (int i = 0; i < rows1; i++)
        for (int j = 0; j < cols2; j++)
            for (int k = 0; k < rows2; k++)
                result[i][j] += a[i][k] * b[k][j];
    return result;
}

static double[][] Pivotize(double[][] m)
{
    int n = m.Length;
    var im = Zeros(n, n);
    for (int i = 0; i < n; i++) im[i][i] = 1.0;
    for (int i = 0; i < n; i++)
    {
        double maxVal = m[i][i];
        int row = i;
        for (int j = i; j < n; j++)
            if (m[j][i] > maxVal) { maxVal = m[j][i]; row = j; }
        if (i != row) (im[i], im[row]) = (im[row], im[i]);
    }
    return im;
}

static (double[][], double[][], double[][]) Lu(double[][] a)
{
    int n = a.Length;
    var l = Zeros(n, n);
    var u = Zeros(n, n);
    var p = Pivotize(a);
    var a2 = MatrixMultiply(p, a);
    for (int j = 0; j < n; j++)
    {
        l[j][j] = 1.0;
        for (int i = 0; i < j + 1; i++)
        {
            double s1 = 0.0;
            for (int k = 0; k < i; k++) s1 += u[k][j] * l[i][k];
            u[i][j] = a2[i][j] - s1;
        }
        for (int i = j; i < n; i++)
        {
            double s2 = 0.0;
            for (int k = 0; k < j; k++) s2 += u[k][j] * l[i][k];
            l[i][j] = (a2[i][j] - s2) / u[j][j];
        }
    }
    return (l, u, p);
}

// the title, then each row as "[ a  b  c ]" with every value fixed to prec decimals and right-aligned to width
static void PrintMatrix(string title, double[][] m, int width, int prec)
{
    Console.WriteLine("\n" + title);
    foreach (var row in m)
        Console.WriteLine("[ " + string.Join("  ", row.Select(x => x.ToString("F" + prec, CultureInfo.InvariantCulture).PadLeft(width))) + " ]");
}

var a1 = new double[][] { new double[] { 1, 3, 5 }, new double[] { 2, 4, 7 }, new double[] { 1, 1, 0 } };
var (l1, u1, p1) = Lu(a1);
Console.WriteLine("EXAMPLE 1:-");
PrintMatrix("A:", a1, 1, 0);
PrintMatrix("L:", l1, 7, 5);
PrintMatrix("U:", u1, 8, 5);
PrintMatrix("P:", p1, 1, 0);

var a2 = new double[][] { new double[] { 11, 9, 24, 2 }, new double[] { 1, 5, 2, 6 }, new double[] { 3, 17, 18, 1 }, new double[] { 2, 5, 7, 1 } };
var (l2, u2, p2) = Lu(a2);
Console.WriteLine("\nEXAMPLE 2:-");
PrintMatrix("A:", a2, 2, 0);
PrintMatrix("L:", l2, 7, 5);
PrintMatrix("U:", u2, 8, 5);
PrintMatrix("P:", p2, 1, 0);
