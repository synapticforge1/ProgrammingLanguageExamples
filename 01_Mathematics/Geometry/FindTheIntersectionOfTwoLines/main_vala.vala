// Rosetta Code: Find the intersection of two lines - https://rosettacode.org/wiki/Find_the_intersection_of_two_lines
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
bool line_intersect(double ax1, double ay1, double ax2, double ay2,
                    double bx1, double by1, double bx2, double by2,
                    out double x, out double y) {
    x = 0;
    y = 0;
    double d = (by2 - by1) * (ax2 - ax1) - (bx2 - bx1) * (ay2 - ay1);
    if (d == 0) return false;
    double uA = ((bx2 - bx1) * (ay1 - by1) - (by2 - by1) * (ax1 - bx1)) / d;
    double uB = ((ax2 - ax1) * (ay1 - by1) - (ay2 - ay1) * (ax1 - bx1)) / d;
    if (!(0 <= uA && uA <= 1 && 0 <= uB && uB <= 1)) return false;
    x = ax1 + uA * (ax2 - ax1);
    y = ay1 + uA * (ay2 - ay1);
    return true;
}

void main() {
    double x, y;
    // one decimal (the result is exactly 5.0)
    if (line_intersect(4, 0, 6, 10, 0, 3, 10, 7, out x, out y)) {
        print("(%.1f, %.1f)\n", x, y);
    } else {
        print("None\n");
    }
}
