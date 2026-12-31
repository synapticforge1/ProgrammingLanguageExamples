// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
double[,] mat_mult (double[,] a, double[,] b, int m, int n, int p) {
    var c = new double[m, p];
    for (int row = 0; row < m; row++) {
        for (int col = 0; col < p; col++) {
            c[row, col] = 0;
            for (int i = 0; i < n; i++) {
                c[row, col] += a[row, i] * b[i, col];
            }
        }
    }
    return c;
}

void main () {
    double[,] a = { {-1, 1, 4}, {6, -4, 2}, {-3, 5, 0}, {3, 7, -2} };
    double[,] b = { {-1, 1, 4, 8}, {6, 9, 10, 2}, {11, -4, 5, -3} };
    var c = mat_mult (a, b, 4, 3, 4);
    for (int row = 0; row < 4; row++) {
        var sb = new StringBuilder ("[");
        for (int col = 0; col < 4; col++) {
            if (col > 0) sb.append (", ");
            sb.append ("%8.2f".printf (c[row, col]));
        }
        sb.append ("]");
        print ("%s\n", sb.str);
    }
}
