// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Transliterated from main_py.py (Rosetta Code has no Vala solution); atan, cos, sin and sqrt are loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);

LibmFn c_atan;
LibmFn c_cos;
LibmFn c_sin;
LibmFn c_sqrt;

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
string fmt (double x) {
    string s = "%.14g".printf (x);
    if (!s.contains (".") && !s.contains ("e")) {
        s += ".0";
    }
    return s;
}

double hypotenuse (double leg, double other_leg) {
    return c_sqrt (leg * leg + other_leg * other_leg);
}

struct Vector {
    public double slope;
    public double length;

    public Vector (double slope, double length) {
        this.slope = slope;
        this.length = length;
    }

    public double angle () {
        return c_atan (slope);
    }

    public double x () {
        return length * c_sin (angle ());
    }

    public double y () {
        return length * c_cos (angle ());
    }

    public Vector add (Vector other) {
        double new_x = x () + other.x ();
        double new_y = y () + other.y ();
        return Vector (new_y / new_x, hypotenuse (new_x, new_y));
    }

    public Vector neg () {
        return Vector (slope, -length);
    }

    public Vector sub (Vector other) {
        return add (other.neg ());
    }

    public Vector mul (double scalar) {
        return Vector (slope, length * scalar);
    }

    public Vector div (double scalar) {
        return mul (1 / scalar);
    }

    public string to_string () {
        return "Vector(slope=%s, length=%s)".printf (fmt (slope), fmt (length));
    }
}

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    c_atan = (LibmFn) dlsym (m, "atan");
    c_cos = (LibmFn) dlsym (m, "cos");
    c_sin = (LibmFn) dlsym (m, "sin");
    c_sqrt = (LibmFn) dlsym (m, "sqrt");

    var v1 = Vector (1, 1);

    print ("Pretty print:\n%s\n\n", v1.to_string ());

    print ("Addition:\n");
    var v2 = v1.add (v1);
    print ("%s\n\n", v2.to_string ());

    print ("Subtraction:\n%s\n\n", v2.sub (v1).to_string ());

    print ("Multiplication:\n%s\n\n", v1.mul (2).to_string ());

    print ("Division:\n%s\n", v2.div (2).to_string ());
}
