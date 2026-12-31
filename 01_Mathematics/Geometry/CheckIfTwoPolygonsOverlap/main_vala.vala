// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A polygon is a flat array of x, y pairs; no maths library is needed (only + - * and comparisons).
struct Vector2 {
    public double x;
    public double y;
}

struct Projection {
    public double min;
    public double max;
}

double dot (Vector2 v1, Vector2 v2) {
    return v1.x * v2.x + v1.y * v2.y;
}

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
    double min_proj = dot (axis, Vector2 () { x = poly[0], y = poly[1] });
    double max_proj = min_proj;
    for (int i = 1; i < n; i++) {
        double p = dot (axis, Vector2 () { x = poly[2 * i], y = poly[2 * i + 1] });
        if (p < min_proj) {
            min_proj = p;
        } else if (p > max_proj) {
            max_proj = p;
        }
    }
    return Projection () { min = min_proj, max = max_proj };
}

bool projections_overlap (Projection proj1, Projection proj2) {
    if (proj1.max < proj2.min || proj2.max < proj1.min) {
        return false;
    }
    return true;
}

bool polygons_overlap (double[] poly1, double[] poly2) {
    var axes1 = get_axes (poly1);
    var axes2 = get_axes (poly2);
    for (int k = 0; k < axes1.length + axes2.length; k++) {
        Vector2 axis = (k < axes1.length) ? axes1[k] : axes2[k - axes1.length];
        var proj1 = project_onto_axis (poly1, axis);
        var proj2 = project_onto_axis (poly2, axis);
        if (!projections_overlap (proj1, proj2)) {
            return false;
        }
    }
    return true;
}

string poly_str (double[] poly) {
    var sb = new StringBuilder ("{");
    int n = poly.length / 2;
    for (int i = 0; i < n; i++) {
        if (i > 0) {
            sb.append (", ");
        }
        sb.append ("{%d, %d}".printf ((int) poly[2 * i], (int) poly[2 * i + 1]));
    }
    sb.append ("}");
    return sb.str;
}

void report (string n1, double[] p1, string n2, double[] p2) {
    string r = polygons_overlap (p1, p2) ? "True" : "False";
    print ("%s = %s, \n%s = %s \n=> %s and %s overlap? %s\n\n", n1, poly_str (p1), n2, poly_str (p2), n1, n2, r);
}

void main () {
    double[] poly1 = { 0, 0, 0, 2, 1, 4, 2, 2, 2, 0 };
    double[] poly2 = { 4, 0, 4, 2, 5, 4, 6, 2, 6, 0 };
    double[] poly3 = { 1, 0, 1, 2, 5, 4, 9, 2, 9, 0 };

    report ("poly1", poly1, "poly2", poly2);
    report ("poly1", poly1, "poly3", poly3);
    report ("poly2", poly2, "poly3", poly3);
}
