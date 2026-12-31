// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output format (double elements instead of int, one "[a, b, c, d]" line per row with F1 like main_py.py). See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.Linq;

Console.OutputEncoding = new System.Text.UTF8Encoding(false);
double[,] matrix = new double[3, 4]{
    {  1, 2, -1,  -4 },
    {  2, 3, -1, -11 },
    { -2, 0, -3,  22 }
};
matrix = Rref.Run(matrix);
for (int r = 0; r < matrix.GetLength(0); r++)
{
    var parts = Enumerable.Range(0, matrix.GetLength(1)).Select(c => matrix[r, c].ToString("F1", CultureInfo.InvariantCulture));
    Console.WriteLine("[" + string.Join(", ", parts) + "]");
}

static class Rref
{
    public static double[,] Run(double[,] matrix)
    {
        int lead = 0, rowCount = matrix.GetLength(0), columnCount = matrix.GetLength(1);
        for (int r = 0; r < rowCount; r++)
        {
            if (columnCount <= lead) break;
            int i = r;
            while (matrix[i, lead] == 0)
            {
                i++;
                if (i == rowCount)
                {
                    i = r;
                    lead++;
                    if (columnCount == lead)
                    {
                    lead--;
                    break;
                    }
                }
            }
            for (int j = 0; j < columnCount; j++)
            {
                double temp = matrix[r, j];
                matrix[r, j] = matrix[i, j];
                matrix[i, j] = temp;
            }
            double div = matrix[r, lead];
            if(div != 0)
                for (int j = 0; j < columnCount; j++) matrix[r, j] /= div;
            for (int j = 0; j < rowCount; j++)
            {
                if (j != r)
                {
                    double sub = matrix[j, lead];
                    for (int k = 0; k < columnCount; k++) matrix[j, k] -= (sub * matrix[r, k]);
                }
            }
            lead++;
        }
        return matrix;
    }
}
