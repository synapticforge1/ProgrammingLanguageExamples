// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

double[,] zeros (int r, int c) {
    var m = new double[r, c];
    for (int i = 0; i < r; i++) {
        for (int j = 0; j < c; j++) {
            m[i, j] = 0.0;
        }
    }
    return m;
}

double[,] matrix_multiply (double[,] a, double[,] b) {
    int rows1 = a.length[0], cols1 = a.length[1];
    int rows2 = b.length[0], cols2 = b.length[1];
    assert (cols1 == rows2);
    var result = zeros (rows1, cols2);
    for (int i = 0; i < rows1; i++) {
        for (int j = 0; j < cols2; j++) {
            for (int k = 0; k < rows2; k++) {
                result[i, j] += a[i, k] * b[k, j];
            }
        }
    }
    return result;
}

double[,] pivotize (double[,] m) {
    int n = m.length[0];
    var im = zeros (n, n);
    for (int i = 0; i < n; i++) {
        im[i, i] = 1.0;
    }
    for (int i = 0; i < n; i++) {
        double max_val = m[i, i];
        int row = i;
        for (int j = i; j < n; j++) {
            if (m[j, i] > max_val) {
                max_val = m[j, i];
                row = j;
            }
        }
        if (i != row) {
            for (int c = 0; c < n; c++) {
                double t = im[i, c];
                im[i, c] = im[row, c];
                im[row, c] = t;
            }
        }
    }
    return im;
}

void lu (double[,] a, out double[,] l, out double[,] u, out double[,] p) {
    int n = a.length[0];
    l = zeros (n, n);
    u = zeros (n, n);
    p = pivotize (a);
    var a2 = matrix_multiply (p, a);

    for (int j = 0; j < n; j++) {
        l[j, j] = 1.0;
        for (int i = 0; i < j + 1; i++) {
            double s1 = 0.0;
            for (int k = 0; k < i; k++) {
                s1 += u[k, j] * l[i, k];
            }
            u[i, j] = a2[i, j] - s1;
        }
        for (int i = j; i < n; i++) {
            double s2 = 0.0;
            for (int k = 0; k < j; k++) {
                s2 += u[k, j] * l[i, k];
            }
            l[i, j] = (a2[i, j] - s2) / u[j, j];
        }
    }
}

// the title, then each row as "[ a  b  c ]" with every value formatted by fmt (a printf pattern)
void print_matrix (string title, double[,] m, string fmt) {
    print ("\n%s\n", title);
    for (int i = 0; i < m.length[0]; i++) {
        var sb = new StringBuilder ("[ ");
        for (int j = 0; j < m.length[1]; j++) {
            if (j > 0) {
                sb.append ("  ");
            }
            sb.append (fmt.printf (m[i, j]));
        }
        sb.append (" ]");
        print ("%s\n", sb.str);
    }
}

void main () {
    double[,] a1 = { { 1, 3, 5 }, { 2, 4, 7 }, { 1, 1, 0 } };
    double[,] l1, u1, p1;
    lu (a1, out l1, out u1, out p1);
    print ("EXAMPLE 1:-\n");
    print_matrix ("A:", a1, "%1.0f");
    print_matrix ("L:", l1, "%7.5f");
    print_matrix ("U:", u1, "%8.5f");
    print_matrix ("P:", p1, "%1.0f");

    double[,] a2 = { { 11, 9, 24, 2 }, { 1, 5, 2, 6 }, { 3, 17, 18, 1 }, { 2, 5, 7, 1 } };
    double[,] l2, u2, p2;
    lu (a2, out l2, out u2, out p2);
    print ("\nEXAMPLE 2:-\n");
    print_matrix ("A:", a2, "%2.0f");
    print_matrix ("L:", l2, "%7.5f");
    print_matrix ("U:", u2, "%8.5f");
    print_matrix ("P:", p2, "%1.0f");
}
