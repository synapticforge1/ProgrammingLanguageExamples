// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int find_sum(int[5][5]* m)
{
    int sum = 0;
    for (int i = 1; i < 5; i++)
    {
        for (int j = 0; j < i; j++)
        {
            sum += (*m)[i][j];
        }
    }
    return sum;
}

fn void main()
{
    int[5][5] data = {
        { 1, 3, 7, 8, 10 },
        { 2, 4, 16, 14, 4 },
        { 3, 1, 9, 18, 11 },
        { 12, 14, 17, 18, 20 },
        { 7, 1, 3, 9, 5 }
    };
    io::printfn("%d", find_sum(&data));
}
