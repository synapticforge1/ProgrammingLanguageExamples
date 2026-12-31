// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int N = 3;

// reduced row echelon form of an N x 2N matrix, in place
fn void to_reduced_row_echelon_form(double[2 * N][N]* m)
{
    int lead = 0;
    int row_count = N;
    int col_count = 2 * N;
    for (int r = 0; r < row_count; r++)
    {
        if (col_count <= lead) return;
        int i = r;
        while ((*m)[i][lead] == 0)
        {
            i++;
            if (row_count == i)
            {
                i = r;
                lead++;
                if (col_count == lead) return;
            }
        }
        double[2 * N] tmp = (*m)[i];
        (*m)[i] = (*m)[r];
        (*m)[r] = tmp;
        double div = (*m)[r][lead];
        if (div != 0)
        {
            for (int j = 0; j < col_count; j++) (*m)[r][j] /= div;
        }
        for (int k = 0; k < row_count; k++)
        {
            if (k != r)
            {
                double mult = (*m)[k][lead];
                for (int j = 0; j < col_count; j++) (*m)[k][j] -= (*m)[r][j] * mult;
            }
        }
        lead++;
    }
}

fn double[N][N] inverse(double[N][N] a)
{
    double[2 * N][N] aug;
    for (int i = 0; i < N; i++)
    {
        for (int j = 0; j < 2 * N; j++) aug[i][j] = 0;
        for (int j = 0; j < N; j++) aug[i][j] = a[i][j];
        // augment by identity matrix to the right
        aug[i][i + N] = 1.0;
    }
    to_reduced_row_echelon_form(&aug);
    double[N][N] inv;
    for (int i = 0; i < N; i++)
    {
        for (int j = 0; j < N; j++) inv[i][j] = aug[i][j + N];
    }
    return inv;
}

fn void printf_matrix(double[N][N] m, String title)
{
    io::printn(title);
    io::printn("");
    for (int r = 0; r < N; r++)
    {
        io::print(r == 0 ? "[[" : " [");
        for (int c = 0; c < N; c++)
        {
            if (c > 0) io::print(" ");
            io::printf("%10.6f", m[r][c]);
        }
        io::printn(r == N - 1 ? "]]" : "]");
    }
    io::printn("");
}

fn void main()
{
    double[N][N] a = { { 1.0, 2.0, 3.0 }, { 4.0, 1.0, 6.0 }, { 7.0, 8.0, 9.0 } };
    printf_matrix(inverse(a), "Inverse of A is :");

    double[N][N] b = { { 2.0, -1.0, 0.0 }, { -1.0, 2.0, -1.0 }, { 0.0, -1.0, 2.0 } };
    printf_matrix(inverse(b), "Inverse of B is :");
}
