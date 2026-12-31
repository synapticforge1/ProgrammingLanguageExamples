// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.array : join;
import std.format : format;

struct Vector2 {
    double x, y;
}

struct Projection {
    double min, max;
}

double dot(Vector2 v1, Vector2 v2) {
    return v1.x * v2.x + v1.y * v2.y;
}

Vector2[] getAxes(const double[2][] poly) {
    Vector2[] axes;
    foreach (i; 0 .. poly.length) {
        auto v1 = poly[i];
        auto j = (i + 1 == poly.length) ? 0 : i + 1;
        auto v2 = poly[j];
        auto edge = Vector2(v1[0] - v2[0], v1[1] - v2[1]);
        axes ~= Vector2(-edge.y, edge.x);
    }
    return axes;
}

Projection projectOntoAxis(const double[2][] poly, Vector2 axis) {
    double minProj = dot(axis, Vector2(poly[0][0], poly[0][1]));
    double maxProj = minProj;
    foreach (i; 1 .. poly.length) {
        double p = dot(axis, Vector2(poly[i][0], poly[i][1]));
        if (p < minProj) {
            minProj = p;
        } else if (p > maxProj) {
            maxProj = p;
        }
    }
    return Projection(minProj, maxProj);
}

bool projectionsOverlap(Projection proj1, Projection proj2) {
    if (proj1.max < proj2.min || proj2.max < proj1.min) return false;
    return true;
}

bool polygonsOverlap(const double[2][] poly1, const double[2][] poly2) {
    foreach (axis; getAxes(poly1) ~ getAxes(poly2)) {
        auto proj1 = projectOntoAxis(poly1, axis);
        auto proj2 = projectOntoAxis(poly2, axis);
        if (!projectionsOverlap(proj1, proj2)) return false;
    }
    return true;
}

string polyStr(const double[2][] poly) {
    string[] parts;
    foreach (p; poly)
        parts ~= format("{%d, %d}", cast(long) p[0], cast(long) p[1]);
    return "{" ~ parts.join(", ") ~ "}";
}

void report(string n1, const double[2][] p1, string n2, const double[2][] p2) {
    string r = polygonsOverlap(p1, p2) ? "True" : "False";
    writeln(n1, " = ", polyStr(p1), ", \n", n2, " = ", polyStr(p2), " \n=> ", n1, " and ", n2, " overlap? ", r, "\n");
}

void main() {
    double[2][] poly1 = [[0, 0], [0, 2], [1, 4], [2, 2], [2, 0]];
    double[2][] poly2 = [[4, 0], [4, 2], [5, 4], [6, 2], [6, 0]];
    double[2][] poly3 = [[1, 0], [1, 2], [5, 4], [9, 2], [9, 0]];

    report("poly1", poly1, "poly2", poly2);
    report("poly1", poly1, "poly3", poly3);
    report("poly2", poly2, "poly3", poly3);
}
