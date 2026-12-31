// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (Rosetta Code has no Vala solution); sqrt is loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
// One-sided Jacobi method, needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74).
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);

LibmFn c_sqrt;

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
string fmt (double x) {
    string s = "%.14g".printf (x);
    if (!s.contains (".") && !s.contains ("e")) {
        s += ".0";
    }
    return s;
}

string row_text (double[] r) {
    var sb = new StringBuilder ("[");
    for (int j = 0; j < r.length; j++) {
        if (j > 0) {
            sb.append (", ");
        }
        sb.append (fmt (r[j]));
    }
    sb.append ("]");
    return sb.str;
}

double[] get_row (double[,] a, int i, int n) {
    double[] r = new double[n];
    for (int j = 0; j < n; j++) {
        r[j] = a[i, j];
    }
    return r;
}

// a = u * diag(sigma) * vt (u and vt are filled in)
void svd (double[,] a, int m, int n, double[,] u, double[] sigma, double[,] vt) {
    double[,] w = new double[m, n];
    double[,] v = new double[n, n];
    for (int i = 0; i < m; i++) {
        for (int j = 0; j < n; j++) {
            w[i, j] = a[i, j];
        }
    }
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            v[i, j] = (i == j) ? 1.0 : 0.0;
        }
    }
    for (int sweep = 0; sweep < 100; sweep++) {
        double off = 0.0;
        for (int p = 0; p < n - 1; p++) {
            for (int q = p + 1; q < n; q++) {
                double alpha = 0.0;
                double beta = 0.0;
                double gamma = 0.0;
                for (int i = 0; i < m; i++) {
                    alpha += w[i, p] * w[i, p];
                    beta += w[i, q] * w[i, q];
                    gamma += w[i, p] * w[i, q];
                }
                off = double.max (off, gamma.abs ());
                if (alpha == 0.0 || beta == 0.0 || gamma.abs () <= 1e-14 * c_sqrt (alpha * beta)) {
                    continue;
                }
                double zeta = (beta - alpha) / (2.0 * gamma);
                double tt = 1.0 / (zeta.abs () + c_sqrt (1.0 + zeta * zeta));
                double t = (zeta < 0.0) ? -tt : tt;
                double c = 1.0 / c_sqrt (1.0 + t * t);
                double s = c * t;
                for (int i = 0; i < m; i++) {
                    double wp = w[i, p];
                    double wq = w[i, q];
                    w[i, p] = c * wp - s * wq;
                    w[i, q] = s * wp + c * wq;
                }
                for (int i = 0; i < n; i++) {
                    double vp = v[i, p];
                    double vq = v[i, q];
                    v[i, p] = c * vp - s * vq;
                    v[i, q] = s * vp + c * vq;
                }
            }
        }
        if (off < 1e-13) {
            break;
        }
    }
    double[] sg = new double[n];
    for (int j = 0; j < n; j++) {
        double norm = 0.0;
        for (int i = 0; i < m; i++) {
            norm += w[i, j] * w[i, j];
        }
        sg[j] = c_sqrt (norm);
    }
    // order of the columns by singular value, descending (insertion sort, stable)
    int[] order = new int[n];
    for (int j = 0; j < n; j++) {
        int k = j;
        while (k > 0 && sg[order[k - 1]] < sg[j]) {
            order[k] = order[k - 1];
            k--;
        }
        order[k] = j;
    }
    for (int nj = 0; nj < n; nj++) {
        int oj = order[nj];
        sigma[nj] = sg[oj];
        for (int i = 0; i < m; i++) {
            u[i, nj] = (sg[oj] > 0.0) ? w[i, oj] / sg[oj] : 0.0;
        }
        for (int i = 0; i < n; i++) {
            vt[nj, i] = v[i, oj];
        }
    }
    for (int j = 0; j < n; j++) {
        double first = 0.0;
        for (int i = 0; i < m; i++) {
            if (u[i, j].abs () > 1e-9) {
                first = u[i, j];
                break;
            }
        }
        if (first < 0.0) {
            for (int i = 0; i < m; i++) {
                u[i, j] = -u[i, j];
            }
            for (int i = 0; i < n; i++) {
                vt[j, i] = -vt[j, i];
            }
        }
    }
}

void main () {
    void* lib = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    c_sqrt = (LibmFn) dlsym (lib, "sqrt");
    int[] dim_m = { 2, 3 };
    int[] dim_n = { 2, 2 };
    double[] flat0 = { 3, 0, 4, 5 };
    double[] flat1 = { 1, 2, 4, 5, 5, 3 };
    for (int idx = 0; idx < 2; idx++) {
        int m = dim_m[idx];
        int n = dim_n[idx];
        double[] flat = (idx == 0) ? flat0 : flat1;
        double[,] a = new double[m, n];
        for (int i = 0; i < m; i++) {
            for (int j = 0; j < n; j++) {
                a[i, j] = flat[i * n + j];
            }
        }
        double[,] u = new double[m, n];
        double[,] vt = new double[n, n];
        double[] sigma = new double[n];
        svd (a, m, n, u, sigma, vt);
        if (idx > 0) {
            print ("\n");
        }
        print ("A (%d x %d):\n", m, n);
        for (int i = 0; i < m; i++) {
            print ("%s\n", row_text (get_row (a, i, n)));
        }
        print ("\nU Factor:\n");
        for (int i = 0; i < m; i++) {
            print ("%s\n", row_text (get_row (u, i, n)));
        }
        print ("\nSingular Values:\n");
        print ("%s\n", row_text (sigma));
        print ("\nVT Factor:\n");
        for (int i = 0; i < n; i++) {
            print ("%s\n", row_text (get_row (vt, i, n)));
        }
        double err = 0.0;
        for (int i = 0; i < m; i++) {
            for (int j = 0; j < n; j++) {
                double sum = 0.0;
                for (int k = 0; k < n; k++) {
                    sum += u[i, k] * sigma[k] * vt[k, j];
                }
                err = double.max (err, (sum - a[i, j]).abs ());
            }
        }
        print ("\nU * Sigma * VT reproduces A: %s\n", (err < 1e-12) ? "yes" : "no");
    }
}
