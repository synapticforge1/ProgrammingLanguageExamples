// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Transliterated from main_py.py (Rosetta Code has no Vala solution); sqrt is loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);

struct Cplx {
    public double re;
    public double im;

    public Cplx (double re, double im) {
        this.re = re;
        this.im = im;
    }

    public Cplx conjugate () {
        return Cplx (re, -im);
    }

    public Cplx plus (Cplx b) {
        return Cplx (re + b.re, im + b.im);
    }

    public Cplx times (Cplx b) {
        return Cplx (re * b.re - im * b.im, re * b.im + im * b.re);
    }
}

class Matrix {
    public int rows;
    public int cols;
    public Cplx[] e;

    public Matrix (int rows, int cols) {
        this.rows = rows;
        this.cols = cols;
        this.e = new Cplx[rows * cols];
        for (int i = 0; i < rows * cols; i++) {
            this.e[i] = Cplx (0, 0);
        }
    }

    public Cplx at (int i, int j) {
        return e[i * cols + j];
    }

    public void set_at (int i, int j, Cplx v) {
        e[i * cols + j] = v;
    }
}

Matrix conjugate_transpose (Matrix m) {
    var r = new Matrix (m.cols, m.rows);
    for (int i = 0; i < m.cols; i++) {
        for (int j = 0; j < m.rows; j++) {
            r.set_at (i, j, m.at (j, i).conjugate ());
        }
    }
    return r;
}

Matrix mmul (Matrix a, Matrix b) {
    var r = new Matrix (a.rows, b.cols);
    for (int i = 0; i < a.rows; i++) {
        for (int j = 0; j < b.cols; j++) {
            var sum = Cplx (0, 0);
            for (int k = 0; k < a.cols; k++) {
                sum = sum.plus (a.at (i, k).times (b.at (k, j)));
            }
            r.set_at (i, j, sum);
        }
    }
    return r;
}

Matrix mi (int n) {
    var r = new Matrix (n, n);
    for (int i = 0; i < n; i++) {
        r.set_at (i, i, Cplx (1, 0));
    }
    return r;
}

bool is_equal (Matrix a, Matrix b) {
    if (a.rows != b.rows || a.cols != b.cols) {
        return false;
    }
    for (int i = 0; i < a.rows; i++) {
        for (int j = 0; j < a.cols; j++) {
            var x = a.at (i, j);
            var y = b.at (i, j);
            if (!((x.re - y.re).abs () < 1e-14 && (x.im - y.im).abs () < 1e-14)) {
                return false;
            }
        }
    }
    return true;
}

bool is_hermitian (Matrix m, Matrix ct) {
    return is_equal (m, ct);
}

bool is_normal (Matrix m, Matrix ct) {
    return is_equal (mmul (m, ct), mmul (ct, m));
}

bool is_unitary (Matrix m, Matrix ct) {
    var mct = mmul (m, ct);
    var ctm = mmul (ct, m);
    return is_equal (mct, ctm) && is_equal (mct, mi (mct.rows));
}

string py_bool (bool b) {
    return b ? "True" : "False";
}

void printm (string comment, Matrix m) {
    print ("%s\n", comment);
    string[] fields = new string[m.rows * m.cols];
    int width = 0;
    for (int i = 0; i < m.rows; i++) {
        for (int j = 0; j < m.cols; j++) {
            var c = m.at (i, j);
            string f = "%g%+gj".printf (c.re, c.im);
            fields[i * m.cols + j] = f;
            if (f.length > width) {
                width = f.length;
            }
        }
    }
    for (int i = 0; i < m.rows; i++) {
        var sb = new StringBuilder ();
        for (int j = 0; j < m.cols; j++) {
            if (j > 0) {
                sb.append (", ");
            }
            string f = fields[i * m.cols + j];
            sb.append (string.nfill (width - f.length, ' '));
            sb.append (f);
        }
        print ("%s\n", sb.str);
    }
}

void main () {
    void* lib = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    LibmFn c_sqrt = (LibmFn) dlsym (lib, "sqrt");
    double x = c_sqrt (2.0) / 2.0;

    var m1 = new Matrix (2, 2);
    m1.set_at (0, 0, Cplx (3, 0));
    m1.set_at (0, 1, Cplx (2, 1));
    m1.set_at (1, 0, Cplx (2, -1));
    m1.set_at (1, 1, Cplx (1, 0));

    var m2 = new Matrix (3, 3);
    double[] d2 = { 1, 1, 0, 0, 1, 1, 1, 0, 1 };
    for (int i = 0; i < 9; i++) {
        m2.e[i] = Cplx (d2[i], 0);
    }

    var m3 = new Matrix (3, 3);
    m3.set_at (0, 0, Cplx (x, 0));
    m3.set_at (0, 1, Cplx (x, 0));
    m3.set_at (1, 0, Cplx (0, -x));
    m3.set_at (1, 1, Cplx (0, x));
    m3.set_at (2, 2, Cplx (0, 1));

    Matrix[] matrices = { m1, m2, m3 };
    foreach (var matrix in matrices) {
        print ("\n");
        printm ("Matrix:", matrix);
        var ct = conjugate_transpose (matrix);
        printm ("Its conjugate transpose:", ct);
        print ("Hermitian? %s.\n", py_bool (is_hermitian (matrix, ct)));
        print ("Normal?    %s.\n", py_bool (is_normal (matrix, ct)));
        print ("Unitary?   %s.\n", py_bool (is_unitary (matrix, ct)));
    }
}
