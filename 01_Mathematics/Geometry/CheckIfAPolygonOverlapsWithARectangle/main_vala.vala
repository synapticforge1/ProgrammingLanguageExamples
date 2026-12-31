// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Vector2 {
    public double x;
    public double y;
}

struct Projection {
    public double min;
    public double max;
}

struct Rectangle {
    public double x;
    public double y;
    public double w;
    public double h;
}

double dot (Vector2 v1, Vector2 v2) {
    return v1.x * v2.x + v1.y * v2.y;
}

// A polygon is an array of x, y pairs stored flat: [x0, y0, x1, y1, ...].
Vector2[] get_axes (double[] poly) {
    int n = poly.length / 2;
    var axes = new Vector2[n];
    for (int i = 0; i < n; i++) {
        int j = (i + 1 == n) ? 0 : i + 1;
        double ex = poly[2 * i] - poly[2 * j];
        double ey = poly[2 * i + 1] - poly[2 * j + 1];
        axes[i] = Vector2 () { x = -ey, y = ex };
    }
    return axes;
}

Projection project_onto_axis (double[] poly, Vector2 axis) {
    int n = poly.length / 2;
    double min_val = axis.x * poly[0] + axis.y * poly[1];
    double max_val = min_val;
    for (int i = 1; i < n; i++) {
        double p = axis.x * poly[2 * i] + axis.y * poly[2 * i + 1];
        if (p < min_val) {
            min_val = p;
        } else if (p > max_val) {
            max_val = p;
        }
    }
    return Projection () { min = min_val, max = max_val };
}

bool projections_overlap (Projection p1, Projection p2) {
    return !(p1.max < p2.min || p2.max < p1.min);
}

double[] rect_to_polygon (Rectangle r) {
    return { r.x, r.y, r.x, r.y + r.h, r.x + r.w, r.y + r.h, r.x + r.w, r.y };
}

bool polygon_overlaps_rect (double[] poly1, Rectangle rect) {
    double[] poly2 = rect_to_polygon (rect);
    Vector2[] axes1 = get_axes (poly1);
    Vector2[] axes2 = get_axes (poly2);
    foreach (var axis in axes1) {
        if (!projections_overlap (project_onto_axis (poly1, axis), project_onto_axis (poly2, axis))) {
            return false;
        }
    }
    foreach (var axis in axes2) {
        if (!projections_overlap (project_onto_axis (poly1, axis), project_onto_axis (poly2, axis))) {
            return false;
        }
    }
    return true;
}

// all coordinates here are whole numbers, printed as integers
string poly_string (double[] poly) {
    var sb = new StringBuilder ("{ ");
    for (int i = 0; i < poly.length / 2; i++) {
        if (i > 0) {
            sb.append (", ");
        }
        sb.append ("{%d, %d}".printf ((int) poly[2 * i], (int) poly[2 * i + 1]));
    }
    sb.append (" }");
    return sb.str;
}

string py_bool (bool b) {
    return b ? "True" : "False";
}

void main () {
    double[] poly = { 0, 0, 0, 2, 1, 4, 2, 2, 2, 0 };
    var rect1 = Rectangle () { x = 4, y = 0, w = 2, h = 2 };
    var rect2 = Rectangle () { x = 1, y = 0, w = 8, h = 2 };
    print ("poly = %s,   rect1 = %s   =>   poly and rect1 overlap? %s\n",
           poly_string (poly), poly_string (rect_to_polygon (rect1)), py_bool (polygon_overlaps_rect (poly, rect1)));
    print ("poly = %s,   rect2 = %s   =>   poly and rect2 overlap? %s\n",
           poly_string (poly), poly_string (rect_to_polygon (rect2)), py_bool (polygon_overlaps_rect (poly, rect2)));
}
