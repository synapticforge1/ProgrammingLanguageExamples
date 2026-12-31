// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Transliterated from main_c.c (Rosetta Code has no Vala solution); the C library's math functions are loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);
[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);
[CCode (has_target = false)]
delegate double LibmFn2 (double x, double y);

delegate double RealFn (double x);

// compose (<<<) :: (b -> c) -> (a -> b) -> a -> c; the closure captures g and f
RealFn compose (owned RealFn g, owned RealFn f) {
    return (x) => g (f (x));
}

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros
string shortest (double x) {
    return "%.14g".printf (x);
}

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    LibmFn c_sin = (LibmFn) dlsym (m, "sin");
    LibmFn c_asin = (LibmFn) dlsym (m, "asin");
    LibmFn c_cos = (LibmFn) dlsym (m, "cos");
    LibmFn c_acos = (LibmFn) dlsym (m, "acos");
    LibmFn2 c_pow = (LibmFn2) dlsym (m, "pow");

    RealFn sin_asin = compose ((x) => c_sin (x), (x) => c_asin (x));
    RealFn cos_acos = compose ((x) => c_cos (x), (x) => c_acos (x));
    RealFn cube_root = compose ((x) => c_pow (x, 3.0), (x) => c_pow (x, 1.0 / 3.0));
    print ("[%s, %s, %s]\n", shortest (sin_asin (0.5)), shortest (cos_acos (0.5)), shortest (cube_root (0.5)));
}
