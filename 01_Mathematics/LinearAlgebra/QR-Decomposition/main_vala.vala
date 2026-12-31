// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Transliterated from main_py.py (Rosetta Code has no Vala solution); sqrt is loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);

LibmFn c_sqrt;

class Mat {
    public int r;
    public int c;
    public double[] d;

    public Mat (int r, int c) {
        this.r = r;
        this.c = c;
        this.d = new double[r * c];
        for (int i = 0; i < r * c; i++) {
            this.d[i] = 0.0;
        }
    }

    public double get_at (int i, int j) {
        return d[i * c + j];
    }

    public void set_at (int i, int j, double v) {
        d[i * c + j] = v;
    }
}

Mat eye (int n) {
    var a = new Mat (n, n);
    for (int i = 0; i < n; i++) {
        a.set_at (i, i, 1.0);
    }
    return a;
}

Mat matmul (Mat a, Mat b) {
    var m = new Mat (a.r, b.c);
    for (int i = 0; i < a.r; i++) {
        for (int j = 0; j < b.c; j++) {
            for (int k = 0; k < b.r; k++) {
                m.set_at (i, j, m.get_at (i, j) + a.get_at (i, k) * b.get_at (k, j));
            }
        }
    }
    return m;
}

// H = I - 2/(v^T v) v v^T, with v = a / (a0 + sign(a0) |a|) and v0 = 1
Mat make_householder (double[] a) {
    double s = 0.0;
    foreach (double x in a) {
        s += x * x;
    }
    double norm = c_sqrt (s);
    double d = a[0] + (a[0] >= 0 ? norm : -norm);
    double[] v = new double[a.length];
    for (int i = 0; i < a.length; i++) {
        v[i] = a[i] / d;
    }
    v[0] = 1.0;
    double vv = 0.0;
    foreach (double x in v) {
        vv += x * x;
    }
    var h = eye (a.length);
    for (int i = 0; i < a.length; i++) {
        for (int j = 0; j < a.length; j++) {
            h.set_at (i, j, h.get_at (i, j) - (2 / vv) * v[i] * v[j]);
        }
    }
    return h;
}

void qr (Mat a0, out Mat q_out, out Mat r_out) {
    int m = a0.r;
    int n = a0.c;
    Mat a = a0;
    Mat q = eye (m);
    int iters = (m == n) ? n - 1 : n;
    for (int i = 0; i < iters; i++) {
        var h = eye (m);
        double[] col = new double[m - i];
        for (int k = 0; k < m - i; k++) {
            col[k] = a.get_at (i + k, i);
        }
        var sub = make_householder (col);
        for (int r = 0; r < m - i; r++) {
            for (int c = 0; c < m - i; c++) {
                h.set_at (i + r, i + c, sub.get_at (r, c));
            }
        }
        q = matmul (q, h);
        a = matmul (h, a);
    }
    q_out = q;
    r_out = a;
}

double[] polyfit (double[] x, double[] y, int n) {
    var a = new Mat (x.length, n + 1);
    for (int i = 0; i < x.length; i++) {
        double p = 1.0;
        for (int j = 0; j <= n; j++) {
            a.set_at (i, j, p);
            p *= x[i];
        }
    }
    Mat q;
    Mat r;
    qr (a, out q, out r);
    int nn = r.c;
    double[] qtb = new double[nn];
    for (int i = 0; i < nn; i++) {
        double s = 0.0;
        for (int k = 0; k < q.r; k++) {
            s += q.get_at (k, i) * y[k];
        }
        qtb[i] = s;
    }
    double[] sol = new double[nn];
    for (int i = nn - 1; i >= 0; i--) {
        double s = 0.0;
        for (int j = i + 1; j < nn; j++) {
            s += r.get_at (i, j) * sol[j];
        }
        sol[i] = (qtb[i] - s) / r.get_at (i, i);
    }
    return sol;
}

// Python repr of round(x, 6); -0.0 shows as 0.0
string fmt (double x) {
    string s = "%.6f".printf (x);
    while (s.has_suffix ("0") && !s.has_suffix (".0")) {
        s = s.substring (0, s.length - 1);
    }
    return s == "-0.0" ? "0.0" : s;
}

void show_row (double[] row) {
    var sb = new StringBuilder ("[");
    for (int j = 0; j < row.length; j++) {
        if (j > 0) {
            sb.append (" ");
        }
        sb.append (fmt (row[j]));
    }
    sb.append ("]");
    print ("%s\n", sb.str);
}

void show (Mat m) {
    for (int i = 0; i < m.r; i++) {
        double[] row = new double[m.c];
        for (int j = 0; j < m.c; j++) {
            row[j] = m.get_at (i, j);
        }
        show_row (row);
    }
}

void main () {
    void* lib = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    c_sqrt = (LibmFn) dlsym (lib, "sqrt");

    var a = new Mat (3, 3);
    double[] data = { 12, -51, 4, 6, 167, -68, -4, 24, -41 };
    for (int i = 0; i < 9; i++) {
        a.d[i] = data[i];
    }
    Mat q;
    Mat r;
    qr (a, out q, out r);
    print ("q:\n");
    show (q);
    print ("r:\n");
    show (r);

    double[] x = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 };
    double[] y = { 1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321 };
    print ("\npolyfit:\n");
    show_row (polyfit (x, y, 2));
}
