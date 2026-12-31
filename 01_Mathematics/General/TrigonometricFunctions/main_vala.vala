// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Transliterated from main_c.c (Rosetta Code has no Vala solution); the C library's math functions are loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros
string g14 (double x) {
    return "%.14g".printf (x);
}

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    LibmFn c_sin = (LibmFn) dlsym (m, "sin");
    LibmFn c_cos = (LibmFn) dlsym (m, "cos");
    LibmFn c_tan = (LibmFn) dlsym (m, "tan");
    LibmFn c_asin = (LibmFn) dlsym (m, "asin");
    LibmFn c_acos = (LibmFn) dlsym (m, "acos");
    LibmFn c_atan = (LibmFn) dlsym (m, "atan");
    double pi = 4 * c_atan (1);
    /* Pi / 4 is 45 degrees. All answers should be the same. */
    double radians = pi / 4;
    double degrees = 45.0;
    print ("Sine: %s %s\n", g14 (c_sin (radians)), g14 (c_sin (degrees * pi / 180)));
    print ("Cosine: %s %s\n", g14 (c_cos (radians)), g14 (c_cos (degrees * pi / 180)));
    print ("Tangent: %s %s\n", g14 (c_tan (radians)), g14 (c_tan (degrees * pi / 180)));
    double temp = c_asin (c_sin (radians));
    print ("Arcsine: %s %s\n", g14 (temp), g14 (temp * 180 / pi));
    temp = c_acos (c_cos (radians));
    print ("Arccosine: %s %s\n", g14 (temp), g14 (temp * 180 / pi));
    temp = c_atan (c_tan (radians));
    print ("Arctangent: %s %s\n", g14 (temp), g14 (temp * 180 / pi));
}
