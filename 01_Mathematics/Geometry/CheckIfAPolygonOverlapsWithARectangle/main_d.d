// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio, std.array, std.algorithm, std.format;

struct Vector2 {
    double x, y;
}

struct Projection {
    double min, max;
}

struct Rectangle {
    double x, y, w, h;
}

double dot(Vector2 v1, Vector2 v2) {
    return v1.x * v2.x + v1.y * v2.y;
}

Vector2[] getAxes(const double[2][] poly) {
    auto axes = new Vector2[poly.length];
    foreach (i; 0 .. poly.length) {
        auto vector1 = Vector2(poly[i][0], poly[i][1]);
        size_t j = (i + 1 == poly.length) ? 0 : i + 1;
        auto vector2 = Vector2(poly[j][0], poly[j][1]);
        auto edge = Vector2(vector1.x - vector2.x, vector1.y - vector2.y);
        axes[i] = Vector2(-edge.y, edge.x);
    }
    return axes;
}

Projection projectOntoAxis(const double[2][] poly, Vector2 axis) {
    double minVal = dot(axis, Vector2(poly[0][0], poly[0][1]));
    double maxVal = minVal;
    foreach (i; 1 .. poly.length) {
        double p = dot(axis, Vector2(poly[i][0], poly[i][1]));
        if (p < minVal) {
            minVal = p;
        } else if (p > maxVal) {
            maxVal = p;
        }
    }
    return Projection(minVal, maxVal);
}

bool projectionsOverlap(Projection p1, Projection p2) {
    return !(p1.max < p2.min || p2.max < p1.min);
}

double[2][] rectToPolygon(Rectangle r) {
    return [[r.x, r.y], [r.x, r.y + r.h], [r.x + r.w, r.y + r.h], [r.x + r.w, r.y]];
}

bool polygonOverlapsRect(const double[2][] poly1, Rectangle rect) {
    auto poly2 = rectToPolygon(rect);
    foreach (axes; [getAxes(poly1), getAxes(poly2)]) {
        foreach (axis; axes) {
            if (!projectionsOverlap(projectOntoAxis(poly1, axis), projectOntoAxis(poly2, axis))) {
                return false;
            }
        }
    }
    return true;
}

// all coordinates here are whole numbers, printed as integers
string polyString(const double[2][] poly) {
    string[] parts;
    foreach (v; poly) {
        parts ~= format("{%d, %d}", cast(long) v[0], cast(long) v[1]);
    }
    return "{ " ~ parts.join(", ") ~ " }";
}

string pyBool(bool b) {
    return b ? "True" : "False";
}

void main() {
    double[2][] poly = [[0, 0], [0, 2], [1, 4], [2, 2], [2, 0]];
    auto rect1 = Rectangle(4, 0, 2, 2);
    auto rect2 = Rectangle(1, 0, 8, 2);
    writefln("poly = %s,   rect1 = %s   =>   poly and rect1 overlap? %s",
        polyString(poly), polyString(rectToPolygon(rect1)), pyBool(polygonOverlapsRect(poly, rect1)));
    writefln("poly = %s,   rect2 = %s   =>   poly and rect2 overlap? %s",
        polyString(poly), polyString(rectToPolygon(rect2)), pyBool(polygonOverlapsRect(poly, rect2)));
}
