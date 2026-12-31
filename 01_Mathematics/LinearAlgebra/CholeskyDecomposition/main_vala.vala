// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Transliterated from main_py.py (Rosetta Code has no Vala solution). sqrt is loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);

LibmFn c_sqrt;

double[,] cholesky (double[,] a, int n) {
    var ret = new double[n, n];
    for (int r = 0; r < n; r++) {
        for (int c = 0; c <= r; c++) {
            double sum = 0.0;
            if (c == r) {
                for (int i = 0; i < c; i++) {
                    sum += ret[c, i] * ret[c, i];
                }
                ret[c, c] = c_sqrt (a[c, c] - sum);
            } else {
                for (int i = 0; i < c; i++) {
                    sum += ret[r, i] * ret[c, i];
                }
                ret[r, c] = (a[r, c] - sum) / ret[c, c];
            }
        }
    }
    return ret;
}

void print_matrix (double[,] a, int n) {
    for (int r = 0; r < n; r++) {
        var sb = new StringBuilder ();
        for (int c = 0; c < n; c++) {
            if (c > 0) {
                sb.append (", ");
            }
            sb.append ("%9.5f".printf (a[r, c]));
        }
        print ("%s\n", sb.str);
    }
}

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    c_sqrt = (LibmFn) dlsym (m, "sqrt");

    double[,] test1 = { { 25.0, 15.0, -5.0 }, { 15.0, 18.0, 0.0 }, { -5.0, 0.0, 11.0 } };
    double[,] test2 = { { 18.0, 22.0, 54.0, 42.0 }, { 22.0, 70.0, 86.0, 62.0 },
                        { 54.0, 86.0, 174.0, 134.0 }, { 42.0, 62.0, 134.0, 106.0 } };

    var chol1 = cholesky (test1, 3);
    var chol2 = cholesky (test2, 4);

    print ("Test 1: \n");
    print_matrix (test1, 3);
    print ("\n");
    print ("Lower Cholesky 1: \n");
    print_matrix (chol1, 3);
    print ("\n");
    print ("Test 2: \n");
    print_matrix (test2, 4);
    print ("\n");
    print ("Lower Cholesky 2: \n");
    print_matrix (chol2, 4);
}
