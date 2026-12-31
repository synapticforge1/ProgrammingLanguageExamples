// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Transliterated from main_rs.rs (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;

static int SumBelowMainDiagonal(int[][] matrix)
{
    int sum = 0;
    for (int row = 1; row < matrix.Length; row++)
    {
        for (int col = 0; col < row; col++)
        {
            sum += matrix[row][col];
        }
    }
    return sum;
}

int[][] matrix =
{
    new[] { 1, 3, 7, 8, 10 },
    new[] { 2, 4, 16, 14, 4 },
    new[] { 3, 1, 9, 18, 11 },
    new[] { 12, 14, 17, 18, 20 },
    new[] { 7, 1, 3, 9, 5 },
};
Console.WriteLine(SumBelowMainDiagonal(matrix));
