// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output format (the matrices and the "[%8.2f, ...]" rows of main_py.py; top-level statements, Show prints the shared row format). See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

double[,] A = new double[,] { { -1, 1, 4 }, { 6, -4, 2 }, { -3, 5, 0 }, { 3, 7, -2 } };
double[,] B = new double[,] { { -1, 1, 4, 8 }, { 6, 9, 10, 2 }, { 11, -4, 5, -3 } };

double[,] C = A.Product(B);
Console.Write(C.Show("F2", 8));

public static class LinearAlgebra
{
    public static double[,] Product(this double[,] a, double[,] b)
    {
        int na = a.GetLength(0), ma = a.GetLength(1);
        int nb = b.GetLength(0), mb = b.GetLength(1);

        if (ma != nb)
        {
            throw new ArgumentException("Incompatible Matrix Sizes.", nameof(b));
        }
        double[,] c = new double[na, mb];
        for (int i = 0; i < na; i++)
        {
            for (int j = 0; j < mb; j++)
            {
                double sum = 0;
                for (int k = 0; k < ma; k++)
                {
                    sum += a[i, k] * b[k, j];
                }
                c[i, j] = sum;
            }
        }
        return c;
    }
    public static string Show(this double[,] a, string formatting = "g4", int columnWidth = 12)
    {
        int na = a.GetLength(0), ma = a.GetLength(1);
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < na; i++)
        {
            sb.Append("[");
            for (int j = 0; j < ma; j++)
            {
                if (j > 0) sb.Append(", ");
                sb.Append(a[i, j].ToString(formatting, CultureInfo.InvariantCulture).PadLeft(columnWidth));
            }
            sb.Append("]\n");
        }
        return sb.ToString();
    }
}
