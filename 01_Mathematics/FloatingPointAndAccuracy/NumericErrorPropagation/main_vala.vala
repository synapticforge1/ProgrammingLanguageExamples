// Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
// Transliterated from main_py.py (Rosetta Code has no Vala solution); the C library's sqrt and pow are loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);
[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);
[CCode (has_target = false)]
delegate double LibmFn2 (double x, double y);

LibmFn c_sqrt;
LibmFn2 c_pow;

// An uncertain number: a value with a one-sigma error (delta). An operand is another Imprecise or a plain double.
class Imprecise : Object {
    public double value;
    public double delta;

    public Imprecise (double value, double delta) {
        this.value = value;
        this.delta = delta.abs ();
    }

    public Imprecise reciprocal () {
        return new Imprecise (1.0 / value, delta / (value * value));
    }

    public Imprecise neg () {
        return new Imprecise (-value, delta);
    }

    public Imprecise add (Imprecise other) {
        return new Imprecise (value + other.value, c_sqrt (delta * delta + other.delta * other.delta));
    }

    public Imprecise add_c (double c) {
        return new Imprecise (value + c, delta);
    }

    public Imprecise sub (Imprecise other) {
        return add (other.neg ());
    }

    public Imprecise sub_c (double c) {
        return add_c (-c);
    }

    public Imprecise mul (Imprecise other) {
        double f = value * other.value;
        double p = delta / value;
        double q = other.delta / other.value;
        return new Imprecise (f, f * c_sqrt (p * p + q * q));
    }

    public Imprecise mul_c (double c) {
        return new Imprecise (value * c, delta * c);
    }

    public Imprecise div (Imprecise other) {
        return mul (other.reciprocal ());
    }

    public Imprecise div_c (double c) {
        return new Imprecise (value / c, delta / c);
    }

    public Imprecise pow (double c) {
        double f = c_pow (value, c);
        return new Imprecise (f, f * c * (delta / value));
    }

    // %.14g, plus ".0" on a whole number (Python's repr); D74: the last digits of the full values depend on the math library
    static string fmt (double x) {
        string s = "%.14g".printf (x);
        if (!s.contains (".") && !s.contains ("e")) {
            s += ".0";
        }
        return s;
    }

    public string to_string () {
        return "I(value=%s, delta=%s)".printf (fmt (value), fmt (delta));
    }
}

Imprecise distance (Imprecise[] p1, Imprecise[] p2) {
    var dx = p1[0].sub (p2[0]);
    var dy = p1[1].sub (p2[1]);
    return dx.pow (2).add (dy.pow (2)).pow (0.5);
}

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    c_sqrt = (LibmFn) dlsym (m, "sqrt");
    c_pow = (LibmFn2) dlsym (m, "pow");

    var x1 = new Imprecise (100, 1.1);
    var x2 = new Imprecise (200, 2.2);
    var y1 = new Imprecise (50, 1.2);
    var y2 = new Imprecise (100, 2.3);

    Imprecise[] p1 = { x1, y1 };
    Imprecise[] p2 = { x2, y2 };
    print ("Distance between points\n");
    print ("  p1: (%s, %s)\n", x1.to_string (), y1.to_string ());
    print ("  and p2: (%s, %s)\n", x2.to_string (), y2.to_string ());
    print ("  = %s\n", distance (p1, p2).to_string ());
}
