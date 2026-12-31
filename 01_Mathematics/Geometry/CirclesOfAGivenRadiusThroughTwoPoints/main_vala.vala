// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Transliterated from main_py.py (Rosetta Code has no Vala solution); sqrt is loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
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

struct Point {
    public double x;
    public double y;
}

struct Circle {
    public double x;
    public double y;
    public double r;
}

// returns the error text, or "" when both circles were computed
string circles_from_p1p2r (Point p1, Point p2, double r, out Circle c1, out Circle c2) {
    c1 = Circle ();
    c2 = Circle ();
    if (r == 0.0) {
        return "radius of zero";
    }
    if (p1.x == p2.x && p1.y == p2.y) {
        return "coincident points gives infinite number of Circles";
    }
    // delta x, delta y between points
    double dx = p2.x - p1.x;
    double dy = p2.y - p1.y;
    // dist between points
    double q = c_sqrt (dx * dx + dy * dy);
    if (q > 2.0 * r) {
        return "separation of points > diameter";
    }
    // halfway point
    double x3 = (p1.x + p2.x) / 2;
    double y3 = (p1.y + p2.y) / 2;
    // distance along the mirror line
    double d = c_sqrt (r * r - (q / 2) * (q / 2));
    c1 = Circle () { x = x3 - d * dy / q, y = y3 + d * dx / q, r = r.abs () };
    c2 = Circle () { x = x3 + d * dy / q, y = y3 - d * dx / q, r = r.abs () };
    return "";
}

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    c_sqrt = (LibmFn) dlsym (m, "sqrt");
    Point[] p1s = { Point () { x = 0.1234, y = 0.9876 }, Point () { x = 0.0, y = 2.0 }, Point () { x = 0.1234, y = 0.9876 }, Point () { x = 0.1234, y = 0.9876 }, Point () { x = 0.1234, y = 0.9876 } };
    Point[] p2s = { Point () { x = 0.8765, y = 0.2345 }, Point () { x = 0.0, y = 0.0 }, Point () { x = 0.1234, y = 0.9876 }, Point () { x = 0.8765, y = 0.2345 }, Point () { x = 0.1234, y = 0.9876 } };
    double[] rs = { 2.0, 1.0, 2.0, 0.5, 0.0 };
    for (int i = 0; i < 5; i++) {
        print ("Through points:\n  Pt(x=%s, y=%s),\n  Pt(x=%s, y=%s)\n  and radius %f\nYou can construct the following circles:\n",
               fmt (p1s[i].x), fmt (p1s[i].y), fmt (p2s[i].x), fmt (p2s[i].y), rs[i]);
        Circle c1;
        Circle c2;
        string err = circles_from_p1p2r (p1s[i], p2s[i], rs[i], out c1, out c2);
        if (err != "") {
            print ("  ERROR: %s\n\n", err);
        } else {
            print ("  Circle(x=%s, y=%s, r=%s)\n", fmt (c1.x), fmt (c1.y), fmt (c1.r));
            print ("  Circle(x=%s, y=%s, r=%s)\n\n", fmt (c2.x), fmt (c2.y), fmt (c2.r));
        }
    }
}
