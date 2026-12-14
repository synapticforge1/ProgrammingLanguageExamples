// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A 2-D array kept in one flat array; `fortran` selects column-major (order='F') storage.
struct Matrix {
    public int[] data;
    public int rows;
    public int cols;
    public bool fortran;

    public int get (int i, int j) {
        return data[fortran ? j * rows + i : i * cols + j];
    }
}

string format_vec (int[] v) {
    var sb = new StringBuilder ("[");
    for (int k = 0; k < v.length; k++) {
        if (k > 0) sb.append_c (' ');
        sb.append (v[k].to_string ());
    }
    sb.append_c (']');
    return sb.str;
}

void print_matrix (string name, Matrix m) {
    print ("%s:\n", name);
    for (int i = 0; i < m.rows; i++) {
        int[] row = new int[m.cols];
        for (int j = 0; j < m.cols; j++) row[j] = m.get (i, j);
        print ("%s%s%s\n", i == 0 ? "[" : " ", format_vec (row), i == m.rows - 1 ? "]" : "");
    }
    print ("\n");
}

// a.reshape(-1): row by row (C order)
int[] reshape (Matrix m) {
    int[] result = {};
    for (int i = 0; i < m.rows; i++)
        for (int j = 0; j < m.cols; j++) result += m.get (i, j);
    return result;
}

// a.reshape(-1, order='F'): column by column
int[] reshape_order_f (Matrix m) {
    int[] result = {};
    for (int j = 0; j < m.cols; j++)
        for (int i = 0; i < m.rows; i++) result += m.get (i, j);
    return result;
}

void main () {
    var a = Matrix () { data = { 1, 2, 3, 4 }, rows = 2, cols = 2, fortran = false }; // stored 1 2 3 4, row-major
    var b = Matrix () { data = { 1, 3, 2, 4 }, rows = 2, cols = 2, fortran = true };  // same values, stored column-major

    print_matrix ("a", a);
    print_matrix ("b", b);
    print ("reshaped a:\n%s\n\n", format_vec (reshape (a)));
    print ("reshaped b:\n%s\n\n", format_vec (reshape (b)));
    print ("reshaped b order a:\n%s\n", format_vec (reshape_order_f (b)));
}
