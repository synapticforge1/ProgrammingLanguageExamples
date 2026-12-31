// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void main()
{
    int n = 5;
    int[5][5] matrix;
    for (int i = 0; i < n; i++) matrix[i][i] = 1;
    io::print("\nIdentity_Matrix_n5: \n\n");
    for (int i = 0; i < n; i++)
    {
        io::print("[");
        for (int j = 0; j < n; j++)
        {
            if (j > 0) io::print(", ");
            io::printf("%d", matrix[i][j]);
        }
        io::printn("]");
    }
}
