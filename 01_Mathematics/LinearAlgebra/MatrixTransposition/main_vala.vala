// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int[,] transpose (int[,] m) {
    int rows = m.length[0];
    int cols = m.length[1];
    var t = new int[cols, rows];
    for (int col = 0; col < cols; col++) {
        for (int row = 0; row < rows; row++) {
            t[col, row] = m[row, col];
        }
    }
    return t;
}

void print_matrix (string label, int[,] m) {
    print ("%s:\n", label);
    for (int i = 0; i < m.length[0]; i++) {
        var sb = new StringBuilder ();
        for (int j = 0; j < m.length[1]; j++) {
            if (j > 0) sb.append (", ");
            sb.append (m[i, j].to_string ());
        }
        print ("  [%s]\n", sb.str);
    }
    print ("\n");
}

void main () {
    int[,] lls = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };
    print_matrix ("Original", lls);
    print_matrix ("Transposed", transpose (lls));
}
