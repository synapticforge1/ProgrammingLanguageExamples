// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

struct Vector2 {
    double x;
    double y;
}

struct Projection {
    double min;
    double max;
}

fn double dot(Vector2 v1, Vector2 v2) {
    return v1.x * v2.x + v1.y * v2.y;
}

// A polygon is a slice of x, y pairs flattened into one array of doubles.
fn Vector2 get_axis(double[] poly, int i) {
    int n = (int)(poly.len / 2);
    int j = (i + 1 == n) ? 0 : i + 1;
    double ex = poly[2 * i] - poly[2 * j];
    double ey = poly[2 * i + 1] - poly[2 * j + 1];
    return { -ey, ex };
}

fn Projection project_onto_axis(double[] poly, Vector2 axis) {
    int n = (int)(poly.len / 2);
    double min_proj = dot(axis, { poly[0], poly[1] });
    double max_proj = min_proj;
    for (int i = 1; i < n; i++) {
        double p = dot(axis, { poly[2 * i], poly[2 * i + 1] });
        if (p < min_proj) {
            min_proj = p;
        } else if (p > max_proj) {
            max_proj = p;
        }
    }
    return { min_proj, max_proj };
}

fn bool projections_overlap(Projection proj1, Projection proj2) {
    if (proj1.max < proj2.min || proj2.max < proj1.min) {
        return false;
    }
    return true;
}

fn bool axes_separate(double[] poly1, double[] poly2, double[] axis_poly) {
    int n = (int)(axis_poly.len / 2);
    for (int i = 0; i < n; i++) {
        Vector2 axis = get_axis(axis_poly, i);
        Projection proj1 = project_onto_axis(poly1, axis);
        Projection proj2 = project_onto_axis(poly2, axis);
        if (!projections_overlap(proj1, proj2)) {
            return true;
        }
    }
    return false;
}

fn bool polygons_overlap(double[] poly1, double[] poly2) {
    if (axes_separate(poly1, poly2, poly1)) {
        return false;
    }
    if (axes_separate(poly1, poly2, poly2)) {
        return false;
    }
    return true;
}

fn void print_poly(double[] poly) {
    int n = (int)(poly.len / 2);
    io::print("{");
    for (int i = 0; i < n; i++) {
        if (i > 0) {
            io::print(", ");
        }
        io::printf("{%d, %d}", (int)poly[2 * i], (int)poly[2 * i + 1]);
    }
    io::print("}");
}

fn void report(String n1, double[] p1, String n2, double[] p2) {
    io::printf("%s = ", n1);
    print_poly(p1);
    io::printf(", \n%s = ", n2);
    print_poly(p2);
    io::printf(" \n=> %s and %s overlap? %s\n\n", n1, n2, polygons_overlap(p1, p2) ? "True" : "False");
}

fn void main() {
    double[10] poly1 = { 0, 0, 0, 2, 1, 4, 2, 2, 2, 0 };
    double[10] poly2 = { 4, 0, 4, 2, 5, 4, 6, 2, 6, 0 };
    double[10] poly3 = { 1, 0, 1, 2, 5, 4, 9, 2, 9, 0 };

    report("poly1", &poly1, "poly2", &poly2);
    report("poly1", &poly1, "poly3", &poly3);
    report("poly2", &poly2, "poly3", &poly3);
}
