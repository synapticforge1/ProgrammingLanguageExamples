// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py: the two matrices A and B, numpy-style brackets, one space between width-10 values; the Vector class is not used and is left out). See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
Matrix A = new Matrix(3, 3, new double[] { 1, 2, 3, 4, 1, 6, 7, 8, 9 });
A.InvPartial();
A.print("Inverse of A is :");
Matrix B = new Matrix(3, 3, new double[] { 2, -1, 0, -1, 2, -1, 0, -1, 2 });
B.InvPartial();
B.print("Inverse of B is :");

class Matrix
{
    private double[] b;
    internal readonly int rows, cols;

    internal Matrix(int rows, int cols)
    {
        this.rows = rows;
        this.cols = cols;
        b = new double[rows * cols];
    }

    internal Matrix(int size)
    {
        this.rows = size;
        this.cols = size;
        b = new double[rows * cols];
        for (int i = 0; i < size; i++)
            this[i, i] = 1;
    }

    internal Matrix(int rows, int cols, double[] initArray)
    {
        this.rows = rows;
        this.cols = cols;
        b = (double[])initArray.Clone();
        if (b.Length != rows * cols) throw new Exception("bad init array");
    }

    internal double this[int row, int col]
    {
        get { return b[row * cols + col]; }
        set { b[row * cols + col] = value; }
    }

    internal void SwapRows(int r1, int r2)
    {
        if (r1 == r2) return;
        int firstR1 = r1 * cols;
        int firstR2 = r2 * cols;
        for (int i = 0; i < cols; i++)
        {
            double tmp = b[firstR1 + i];
            b[firstR1 + i] = b[firstR2 + i];
            b[firstR2 + i] = tmp;
        }
    }

    //with partial pivot
    internal bool InvPartial()
    {
        const double Eps = 1e-12;
        if (rows != cols) throw new Exception("rows != cols for Inv");
        Matrix M = new Matrix(rows); //unitary
        for (int diag = 0; diag < rows; diag++)
        {
            int max_row = diag;
            double max_val = Math.Abs(this[diag, diag]);
            double d;
            for (int row = diag + 1; row < rows; row++)
                if ((d = Math.Abs(this[row, diag])) > max_val)
                {
                    max_row = row;
                    max_val = d;
                }
            if (max_val <= Eps) return false;
            SwapRows(diag, max_row);
            M.SwapRows(diag, max_row);
            double invd = 1 / this[diag, diag];
            for (int col = diag; col < cols; col++)
            {
                this[diag, col] *= invd;
            }
            for (int col = 0; col < cols; col++)
            {
                M[diag, col] *= invd;
            }
            for (int row = 0; row < rows; row++)
            {
                d = this[row, diag];
                if (row != diag)
                {
                    for (int col = diag; col < this.cols; col++)
                    {
                        this[row, col] -= d * this[diag, col];
                    }
                    for (int col = 0; col < this.cols; col++)
                    {
                        M[row, col] -= d * M[diag, col];
                    }
                }
            }
        }
        b = M.b;
        return true;
    }

    internal void print(string title)
    {
        Console.WriteLine(title);
        Console.WriteLine();
        for (int i = 0; i < rows; i++)
        {
            Console.Write(i == 0 ? "[[" : " [");
            for (int j = 0; j < cols; j++)
            {
                if (j > 0) Console.Write(" ");
                Console.Write(this[i, j].ToString("F6", CultureInfo.InvariantCulture).PadLeft(10));
            }
            Console.WriteLine(i == rows - 1 ? "]]" : "]");
        }
        Console.WriteLine();
    }
}
