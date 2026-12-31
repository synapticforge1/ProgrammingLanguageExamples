// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void to_reduced_row_echelon_form(double[4][3]* m)
{
    int row_count = 3;
    int column_count = 4;
    int lead = 0;
    for (int r = 0; r < row_count; r++)
    {
        if (lead >= column_count) return;
        int i = r;
        while ((*m)[i][lead] == 0)
        {
            i++;
            if (i == row_count)
            {
                i = r;
                lead++;
                if (column_count == lead) return;
            }
        }
        double[4] t = (*m)[i];
        (*m)[i] = (*m)[r];
        (*m)[r] = t;
        double lv = (*m)[r][lead];
        for (int j = 0; j < column_count; j++) (*m)[r][j] = (*m)[r][j] / lv;
        for (i = 0; i < row_count; i++)
        {
            if (i != r)
            {
                lv = (*m)[i][lead];
                for (int j = 0; j < column_count; j++) (*m)[i][j] = (*m)[i][j] - lv * (*m)[r][j];
            }
        }
        lead++;
    }
}

fn void main()
{
    double[4][3] mtx = {
        { 1, 2, -1, -4 },
        { 2, 3, -1, -11 },
        { -2, 0, -3, 22 },
    };
    to_reduced_row_echelon_form(&mtx);
    // %.1f: the values are whole numbers, and a negative zero keeps its sign
    for (int r = 0; r < 3; r++)
    {
        io::printf("[");
        for (int c = 0; c < 4; c++)
        {
            if (c > 0) io::printf(", ");
            io::printf("%.1f", mtx[r][c]);
        }
        io::printn("]");
    }
}
