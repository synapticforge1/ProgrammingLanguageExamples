// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Transliterated from main_py.py (Rosetta Code has no Vala solution); the matrix is a flat array in row-major order. Task text: GFDL 1.3. See ATTRIBUTION.md.

// reduced row echelon form of a rows x cols matrix (flat, row-major), in place
void to_reduced_row_echelon_form (double[] m, int row_count, int col_count) {
    int lead = 0;
    for (int r = 0; r < row_count; r++) {
        if (col_count <= lead) return;
        int i = r;
        while (m[i * col_count + lead] == 0) {
            i++;
            if (row_count == i) {
                i = r;
                lead++;
                if (col_count == lead) return;
            }
        }
        for (int j = 0; j < col_count; j++) {
            double t = m[i * col_count + j];
            m[i * col_count + j] = m[r * col_count + j];
            m[r * col_count + j] = t;
        }
        double div = m[r * col_count + lead];
        if (div != 0) {
            for (int j = 0; j < col_count; j++) m[r * col_count + j] /= div;
        }
        for (int k = 0; k < row_count; k++) {
            if (k != r) {
                double mult = m[k * col_count + lead];
                for (int j = 0; j < col_count; j++) {
                    m[k * col_count + j] -= m[r * col_count + j] * mult;
                }
            }
        }
        lead++;
    }
}

double[] inverse (double[] m, int n) {
    double[] aug = new double[n * 2 * n];
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) aug[i * 2 * n + j] = m[i * n + j];
        // augment by identity matrix to the right
        aug[i * 2 * n + i + n] = 1.0;
    }
    to_reduced_row_echelon_form (aug, n, 2 * n);
    double[] inv = new double[n * n];
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) inv[i * n + j] = aug[i * 2 * n + j + n];
    }
    return inv;
}

void printf_matrix (double[] m, int n, string title) {
    print ("%s\n\n", title);
    for (int r = 0; r < n; r++) {
        var sb = new StringBuilder (r == 0 ? "[[" : " [");
        for (int c = 0; c < n; c++) {
            if (c > 0) sb.append (" ");
            sb.append ("%10.6f".printf (m[r * n + c]));
        }
        sb.append (r == n - 1 ? "]]" : "]");
        print ("%s\n", sb.str);
    }
    print ("\n");
}

void main () {
    double[] a = { 1.0, 2.0, 3.0, 4.0, 1.0, 6.0, 7.0, 8.0, 9.0 };
    printf_matrix (inverse (a, 3), 3, "Inverse of A is :");

    double[] b = { 2.0, -1.0, 0.0, -1.0, 2.0, -1.0, 0.0, -1.0, 2.0 };
    printf_matrix (inverse (b, 3), 3, "Inverse of B is :");
}
