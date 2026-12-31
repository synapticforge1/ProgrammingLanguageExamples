// Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
// Transliterated from main_java.java (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The matrices print like main_py.py (whole numbers after rounding; rounded by hand because valac is not linked with -lm).
class Matrix : Object {
    public int rows;
    public int cols;
    public double[] data;

    public Matrix (int rows, int cols) {
        this.rows = rows;
        this.cols = cols;
        this.data = new double[rows * cols];
        for (int i = 0; i < rows * cols; i++) {
            this.data[i] = 0.0;
        }
    }

    public static Matrix from_values (int n, double[] vals) {
        var m = new Matrix (n, n);
        for (int i = 0; i < n * n; i++) {
            m.data[i] = vals[i];
        }
        return m;
    }

    public double get_at (int i, int j) {
        return data[i * cols + j];
    }

    public void set_at (int i, int j, double v) {
        data[i * cols + j] = v;
    }

    public Matrix add (Matrix other) {
        if (rows != other.rows || cols != other.cols) {
            error ("Matrices must have the same dimensions.");
        }
        var c = new Matrix (rows, cols);
        for (int i = 0; i < rows * cols; i++) {
            c.data[i] = data[i] + other.data[i];
        }
        return c;
    }

    public Matrix subtract (Matrix other) {
        if (rows != other.rows || cols != other.cols) {
            error ("Matrices must have the same dimensions.");
        }
        var c = new Matrix (rows, cols);
        for (int i = 0; i < rows * cols; i++) {
            c.data[i] = data[i] - other.data[i];
        }
        return c;
    }

    public Matrix multiply (Matrix other) {
        if (cols != other.rows) {
            error ("Cannot multiply these matrices.");
        }
        var c = new Matrix (rows, other.cols);
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < other.cols; j++) {
                double sum = 0.0;
                for (int k = 0; k < other.rows; k++) {
                    sum += get_at (i, k) * other.get_at (k, j);
                }
                c.set_at (i, j, sum);
            }
        }
        return c;
    }

    // Quarter k (0..3: top-left, top-right, bottom-left, bottom-right).
    public Matrix quarter (int k) {
        int h = rows / 2;
        int r0 = (k / 2) * h;
        int c0 = (k % 2) * h;
        var q = new Matrix (h, h);
        for (int i = 0; i < h; i++) {
            for (int j = 0; j < h; j++) {
                q.set_at (i, j, get_at (r0 + i, c0 + j));
            }
        }
        return q;
    }

    public static Matrix from_quarters (Matrix[] q) {
        int h = q[0].rows;
        var m = new Matrix (2 * h, 2 * h);
        for (int k = 0; k < 4; k++) {
            int r0 = (k / 2) * h;
            int c0 = (k % 2) * h;
            for (int i = 0; i < h; i++) {
                for (int j = 0; j < h; j++) {
                    m.set_at (r0 + i, c0 + j, q[k].get_at (i, j));
                }
            }
        }
        return m;
    }

    public Matrix strassen (Matrix other) {
        if (rows != cols || other.rows != other.cols || rows != other.rows) {
            error ("Matrices must be square and of equal size for Strassen multiplication.");
        }
        if (rows == 0 || (rows & (rows - 1)) != 0) {
            error ("Size of matrix must be a power of two.");
        }
        if (rows == 1) {
            return multiply (other);
        }

        Matrix[] qa = new Matrix[4];
        Matrix[] qb = new Matrix[4];
        for (int k = 0; k < 4; k++) {
            qa[k] = quarter (k);
            qb[k] = other.quarter (k);
        }

        var p1 = qa[1].subtract (qa[3]).strassen (qb[2].add (qb[3]));
        var p2 = qa[0].add (qa[3]).strassen (qb[0].add (qb[3]));
        var p3 = qa[0].subtract (qa[2]).strassen (qb[0].add (qb[1]));
        var p4 = qa[0].add (qa[1]).strassen (qb[3]);
        var p5 = qa[0].strassen (qb[1].subtract (qb[3]));
        var p6 = qa[3].strassen (qb[2].subtract (qb[0]));
        var p7 = qa[2].add (qa[3]).strassen (qb[0]);

        Matrix[] q = new Matrix[4];
        q[0] = p1.add (p2).subtract (p4).add (p6);
        q[1] = p4.add (p5);
        q[2] = p6.add (p7);
        q[3] = p2.subtract (p3).add (p5).subtract (p7);

        return from_quarters (q);
    }

    // Prints like Python: [[19, 22], [43, 50]]; every value is rounded to a whole number.
    public string to_text () {
        var sb = new StringBuilder ("[");
        for (int i = 0; i < rows; i++) {
            if (i > 0) {
                sb.append (", ");
            }
            sb.append ("[");
            for (int j = 0; j < cols; j++) {
                if (j > 0) {
                    sb.append (", ");
                }
                double v = get_at (i, j);
                int64 r = (v < 0) ? (int64) (v - 0.5) : (int64) (v + 0.5);
                sb.append (r.to_string ());
            }
            sb.append ("]");
        }
        sb.append ("]");
        return sb.str;
    }
}

void main () {
    var a = Matrix.from_values (2, { 1, 2, 3, 4 });
    var b = Matrix.from_values (2, { 5, 6, 7, 8 });
    var c = Matrix.from_values (4, { 1, 1, 1, 1, 2, 4, 8, 16, 3, 9, 27, 81, 4, 16, 64, 256 });
    var d = Matrix.from_values (4, {
        4, -3, 4.0 / 3.0, -1.0 / 4.0,
        -13.0 / 3.0, 19.0 / 4.0, -7.0 / 3.0, 11.0 / 24.0,
        3.0 / 2.0, -2, 7.0 / 6.0, -1.0 / 4.0,
        -1.0 / 6.0, 1.0 / 4.0, -1.0 / 6.0, 1.0 / 24.0 });
    var e = Matrix.from_values (4, { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16 });
    var f = Matrix.from_values (4, { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1 });

    print ("Naive matrix multiplication:\n");
    print ("  a * b = %s\n", a.multiply (b).to_text ());
    print ("  c * d = %s\n", c.multiply (d).to_text ());
    print ("  e * f = %s\n", e.multiply (f).to_text ());
    print ("Strassen's matrix multiplication:\n");
    print ("  a * b = %s\n", a.strassen (b).to_text ());
    print ("  c * d = %s\n", c.strassen (d).to_text ());
    print ("  e * f = %s\n", e.strassen (f).to_text ());
}
