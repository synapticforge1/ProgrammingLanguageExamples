// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// each number rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
string num (double x) {
    string s = "%.14g".printf (x);
    if (!s.contains (".") && !s.contains ("e")) {
        s += ".0";
    }
    return s;
}

// Note (Vala 0.56): valac writes a struct X as `struct _X` in its C code, so a struct named Complex would become the C
// keyword _Complex and the C compiler rejects it; this one is named ComplexNumber.
struct ComplexNumber {
    double r;
    double i;

    public string to_string () {
        if (i == 0.0) return num (r);
        if (r == 0.0) return num (i) + "i";
        return num (r) + " + " + num (i) + "i";
    }
}

class Equation {
    private double a;
    private double b;
    private double c;

    public Equation (double a, double b, double c) {
        this.a = a;
        this.b = b;
        this.c = c;
    }

    public string to_string () {
        return "Equation(%s, %s, %s)".printf (num (a), num (b), num (c));
    }

    // the two roots as text: "X1,2 = ..." for a double root
    public string quadratic_roots () {
        double a2 = a + a;
        double d = b * b - 4.0 * a * c; // discriminant
        if (d < 0.0) {
            double r = -b / a2;
            double i = Math.sqrt (-d) / a2;
            ComplexNumber x1 = { r, i };
            ComplexNumber x2 = { r, -i };
            return "X1 = %s, X2 = %s".printf (x1.to_string (), x2.to_string ());
        }
        // avoid calculating -b +/- sqrt(d), to avoid any
        // subtractive cancellation when it is near zero.
        double r = b < 0.0 ? (-b + Math.sqrt (d)) / a2 : (-b - Math.sqrt (d)) / a2;
        double r2 = c / (a * r);
        return r == r2 ? "X1,2 = " + num (r) : "X1 = %s, X2 = %s".printf (num (r), num (r2));
    }
}

void main () {
    Equation[] equations = {
        new Equation (1.0, 22.0, -1323.0),   // two distinct real roots
        new Equation (6.0, -23.0, 20.0),     // with a != 1.0
        new Equation (1.0, -1.0e9, 1.0),     // with one root near zero
        new Equation (1.0, 2.0, 1.0),        // one real root (double root)
        new Equation (1.0, 0.0, 1.0),        // two imaginary roots
        new Equation (1.0, 1.0, 1.0)         // two complex roots
    };
    foreach (var eq in equations) {
        print ("%s\n%s\n", eq.to_string (), eq.quadratic_roots ());
    }
}
