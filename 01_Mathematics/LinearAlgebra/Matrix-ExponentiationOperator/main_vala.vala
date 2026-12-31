// Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int[,] matrix_mul (int[,] m1, int[,] m2) {
    int rows = m1.length[0];
    int inner = m1.length[1];
    int cols = m2.length[1];
    var result = new int[rows, cols];
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            int sum = 0;
            for (int k = 0; k < inner; k++) {
                sum += m1[r, k] * m2[k, c];
            }
            result[r, c] = sum;
        }
    }
    return result;
}

int[,] identity (int size) {
    var m = new int[size, size];
    for (int i = 0; i < size; i++) {
        m[i, i] = 1;
    }
    return m;
}

int[,] matrix_exp (int[,] m, int pow_val) {
    assert (pow_val >= 0);
    var accumulator = identity (m.length[0]);
    for (int i = 0; i < pow_val; i++) {
        accumulator = matrix_mul (accumulator, m);
    }
    return accumulator;
}

void print_table (int[,] data) {
    for (int r = 0; r < data.length[0]; r++) {
        var line = new StringBuilder ();
        for (int c = 0; c < data.length[1]; c++) {
            if (c > 0) {
                line.append (" ");
            }
            line.append ("%5d".printf (data[r, c]));
        }
        print ("%s\n", line.str);
    }
}

void main () {
    int[,] m = { { 3, 2 }, { 2, 1 } };
    for (int i = 0; i < 11; i++) {
        print ("\n%d:\n", i);
        print_table (matrix_exp (m, i));
    }
}
