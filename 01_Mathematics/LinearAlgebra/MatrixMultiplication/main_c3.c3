// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main_c3;
import std::io;

fn void mat_mult(int m, int n, int p, double[] a, double[] b, double[] c)
{
    for (int row = 0; row < m; row++)
    {
        for (int col = 0; col < p; col++)
        {
            c[row * p + col] = 0;
            for (int i = 0; i < n; i++)
            {
                c[row * p + col] += a[row * n + i] * b[i * p + col];
            }
        }
    }
}

fn void mat_show(int m, int p, double[] a)
{
    for (int row = 0; row < m; row++)
    {
        io::print("[");
        for (int col = 0; col < p; col++)
        {
            if (col > 0) io::print(", ");
            io::printf("%8.2f", a[row * p + col]);
        }
        io::printn("]");
    }
}

fn int main()
{
    double[12] a = { -1, 1, 4,
                      6, -4, 2,
                     -3, 5, 0,
                      3, 7, -2 };
    double[12] b = { -1, 1, 4, 8,
                      6, 9, 10, 2,
                     11, -4, 5, -3 };
    double[16] c;

    mat_mult(4, 3, 4, &a, &b, &c);
    mat_show(4, 4, &c);
    return 0;
}
