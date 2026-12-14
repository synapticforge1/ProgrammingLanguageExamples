// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (the Rosetta Code D solution shows the 4-D array task, which the shared output does not cover). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.algorithm : map;
import std.conv : to;
import std.array : array, join;

// A 2-D array kept in one flat array; fortran selects column-major (order='F') storage.
struct Matrix
{
    int[] data;
    size_t rows, cols;
    bool fortran;

    int get(size_t i, size_t j) const
    {
        return data[fortran ? j * rows + i : i * cols + j];
    }
}

string formatVec(const int[] v)
{
    return "[" ~ v.map!(x => x.to!string).join(" ") ~ "]";
}

void printMatrix(string name, const Matrix m)
{
    writeln(name, ":");
    foreach (i; 0 .. m.rows)
    {
        int[] row;
        foreach (j; 0 .. m.cols)
            row ~= m.get(i, j);
        writeln(i == 0 ? "[" : " ", formatVec(row), i == m.rows - 1 ? "]" : "");
    }
    writeln();
}

// a.reshape(-1): row by row (C order)
int[] reshape(const Matrix m)
{
    int[] result;
    foreach (i; 0 .. m.rows)
        foreach (j; 0 .. m.cols)
            result ~= m.get(i, j);
    return result;
}

// a.reshape(-1, order='F'): column by column
int[] reshapeOrderF(const Matrix m)
{
    int[] result;
    foreach (j; 0 .. m.cols)
        foreach (i; 0 .. m.rows)
            result ~= m.get(i, j);
    return result;
}

void main()
{
    auto a = Matrix([1, 2, 3, 4], 2, 2, false); // stored 1 2 3 4, row-major
    auto b = Matrix([1, 3, 2, 4], 2, 2, true);  // same values, stored column-major

    printMatrix("a", a);
    printMatrix("b", b);
    writeln("reshaped a:\n", formatVec(reshape(a)), "\n");
    writeln("reshaped b:\n", formatVec(reshape(b)), "\n");
    writeln("reshaped b order a:\n", formatVec(reshapeOrderF(b)));
}
