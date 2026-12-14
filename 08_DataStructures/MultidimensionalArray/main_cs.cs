// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (the Rosetta Code C sharp solution shows the 4-D array task, which the shared output does not cover). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;

// A 2-D array kept in one flat array; fortran selects column-major (order='F') storage.
var a = new Matrix(new[] { 1, 2, 3, 4 }, 2, 2, false); // stored 1 2 3 4, row-major
var b = new Matrix(new[] { 1, 3, 2, 4 }, 2, 2, true);  // same values, stored column-major

PrintMatrix("a", a);
PrintMatrix("b", b);
Console.WriteLine("reshaped a:\n" + FormatVec(Reshape(a)) + "\n");
Console.WriteLine("reshaped b:\n" + FormatVec(Reshape(b)) + "\n");
Console.WriteLine("reshaped b order a:\n" + FormatVec(ReshapeOrderF(b)));

static string FormatVec(IEnumerable<int> v) => "[" + string.Join(" ", v) + "]";

static void PrintMatrix(string name, Matrix m)
{
    Console.WriteLine(name + ":");
    for (int i = 0; i < m.Rows; i++)
    {
        var row = Enumerable.Range(0, m.Cols).Select(j => m.Get(i, j));
        Console.WriteLine((i == 0 ? "[" : " ") + FormatVec(row) + (i == m.Rows - 1 ? "]" : ""));
    }
    Console.WriteLine();
}

// a.reshape(-1): row by row (C order)
static List<int> Reshape(Matrix m)
{
    var result = new List<int>();
    for (int i = 0; i < m.Rows; i++)
        for (int j = 0; j < m.Cols; j++) result.Add(m.Get(i, j));
    return result;
}

// a.reshape(-1, order='F'): column by column
static List<int> ReshapeOrderF(Matrix m)
{
    var result = new List<int>();
    for (int j = 0; j < m.Cols; j++)
        for (int i = 0; i < m.Rows; i++) result.Add(m.Get(i, j));
    return result;
}

record Matrix(int[] Data, int Rows, int Cols, bool Fortran)
{
    public int Get(int i, int j) => Data[Fortran ? j * Rows + i : i * Cols + j];
}
