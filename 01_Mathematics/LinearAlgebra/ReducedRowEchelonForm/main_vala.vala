// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// rows are fixed at 3 x 4; each value prints with %.1f (the values are whole numbers, a negative zero keeps its sign)
void to_reduced_row_echelon_form (double[,] M, int rowCount, int columnCount) {
    int lead = 0;
    for (int r = 0; r < rowCount; r++) {
        if (lead >= columnCount) {
            return;
        }
        int i = r;
        while (M[i, lead] == 0) {
            i++;
            if (i == rowCount) {
                i = r;
                lead++;
                if (columnCount == lead) {
                    return;
                }
            }
        }
        for (int j = 0; j < columnCount; j++) {
            double t = M[i, j];
            M[i, j] = M[r, j];
            M[r, j] = t;
        }
        double lv = M[r, lead];
        for (int j = 0; j < columnCount; j++) {
            M[r, j] = M[r, j] / lv;
        }
        for (i = 0; i < rowCount; i++) {
            if (i != r) {
                lv = M[i, lead];
                for (int j = 0; j < columnCount; j++) {
                    M[i, j] = M[i, j] - lv * M[r, j];
                }
            }
        }
        lead++;
    }
}

void main () {
    double[,] mtx = {
        { 1, 2, -1, -4 },
        { 2, 3, -1, -11 },
        { -2, 0, -3, 22 }
    };
    to_reduced_row_echelon_form (mtx, 3, 4);
    for (int r = 0; r < 3; r++) {
        var sb = new StringBuilder ("[");
        for (int c = 0; c < 4; c++) {
            if (c > 0) {
                sb.append (", ");
            }
            sb.append ("%.1f".printf (mtx[r, c]));
        }
        sb.append ("]");
        print ("%s\n", sb.str);
    }
}
