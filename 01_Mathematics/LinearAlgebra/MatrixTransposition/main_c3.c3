// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int N = 3;

fn void transpose(int[N][N]* t, int[N][N]* m)
{
    for (int col = 0; col < N; col++)
    {
        for (int row = 0; row < N; row++)
        {
            (*t)[col][row] = (*m)[row][col];
        }
    }
}

fn void print_matrix(String label, int[N][N]* m)
{
    io::printfn("%s:", label);
    for (int i = 0; i < N; i++)
    {
        io::printf("  [");
        for (int j = 0; j < N; j++)
        {
            if (j > 0) io::printf(", ");
            io::printf("%d", (*m)[i][j]);
        }
        io::printn("]");
    }
    io::printn("");
}

fn void main()
{
    int[N][N] lls = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };
    int[N][N] t;
    print_matrix("Original", &lls);
    transpose(&t, &lls);
    print_matrix("Transposed", &t);
}
