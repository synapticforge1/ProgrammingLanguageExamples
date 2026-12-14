// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// A 2-D array kept in one flat array; `fortran` selects column-major (order='F') storage.
struct Matrix
{
    int[4] data;
    int rows;
    int cols;
    bool fortran;
}

fn int Matrix.get(&self, int i, int j)
{
    return self.data[self.fortran ? j * self.rows + i : i * self.cols + j];
}

fn void print_vec(int[] v)
{
    io::print("[");
    foreach (k, x : v)
    {
        if (k > 0) io::print(" ");
        io::printf("%d", x);
    }
    io::print("]");
}

fn void print_matrix(String name, Matrix* m)
{
    io::printfn("%s:", name);
    for (int i = 0; i < m.rows; i++)
    {
        int[2] row;
        for (int j = 0; j < m.cols; j++) row[j] = m.get(i, j);
        io::print(i == 0 ? "[" : " ");
        print_vec(&row);
        io::printn(i == m.rows - 1 ? "]" : "");
    }
    io::printn("");
}

// a.reshape(-1): row by row (C order)
fn void reshape(Matrix* m, int[] out)
{
    int k = 0;
    for (int i = 0; i < m.rows; i++)
    {
        for (int j = 0; j < m.cols; j++) out[k++] = m.get(i, j);
    }
}

// a.reshape(-1, order='F'): column by column
fn void reshape_order_f(Matrix* m, int[] out)
{
    int k = 0;
    for (int j = 0; j < m.cols; j++)
    {
        for (int i = 0; i < m.rows; i++) out[k++] = m.get(i, j);
    }
}

fn void main()
{
    Matrix a = { { 1, 2, 3, 4 }, 2, 2, false };  // stored 1 2 3 4, row-major
    Matrix b = { { 1, 3, 2, 4 }, 2, 2, true };   // same values, stored column-major
    int[4] out;

    print_matrix("a", &a);
    print_matrix("b", &b);
    reshape(&a, &out);
    io::printn("reshaped a:");
    print_vec(&out);
    io::printn("\n");
    reshape(&b, &out);
    io::printn("reshaped b:");
    print_vec(&out);
    io::printn("\n");
    reshape_order_f(&b, &out);
    io::printn("reshaped b order a:");
    print_vec(&out);
    io::printn("");
}
