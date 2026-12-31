// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Transliterated from main_py.py (Rosetta Code has no Vala solution); sqrt is loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    LibmFn c_sqrt = (LibmFn) dlsym (m, "sqrt");
    double old_phi = 1.0;
    double phi = 1.0;
    int iters = 0;
    double limit = 1e-5;
    while (true) {
        phi = 1.0 + 1.0 / old_phi;
        iters++;
        if ((phi - old_phi).abs () <= limit) break;
        old_phi = phi;
    }
    // phi and the error with %.14g: 14 significant digits (D74)
    print ("Final value of phi : %s\n", "%.14g".printf (phi));
    double actual_phi = (1.0 + c_sqrt (5.0)) / 2.0;
    print ("Number of iterations : %d\n", iters);
    print ("Error (approx) : %s\n", "%.14g".printf (phi - actual_phi));
}
