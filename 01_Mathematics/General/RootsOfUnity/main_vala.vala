// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Transliterated from main_py.py (Rosetta Code has no Vala solution); cos and sin are loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
string fmt (double x) {
    string s = "%.14g".printf (x);
    if (!s.contains (".") && !s.contains ("e")) {
        s += ".0";
    }
    return s;
}

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    LibmFn c_cos = (LibmFn) dlsym (m, "cos");
    LibmFn c_sin = (LibmFn) dlsym (m, "sin");
    double pi = 3.14159265358979323846;
    for (int n = 1; n <= 5; n++) {
        var sb = new StringBuilder ("[1");
        for (int k = 1; k < n; k++) {
            double a = k * 2 * pi / n;
            double r = c_cos (a);
            double i = c_sin (a);
            if (r.abs () < 1e-6) r = 0.0;
            if (i.abs () < 1e-6) i = 0.0;
            if (i == 0.0) {
                sb.append (", " + fmt (r));
            } else if (r == 0.0) {
                sb.append (", " + fmt (i) + "i");
            } else {
                sb.append (", " + fmt (r) + " + " + fmt (i) + "i");
            }
        }
        sb.append ("]");
        print ("%s\n", sb.str);
    }
}
