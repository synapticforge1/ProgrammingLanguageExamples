// Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Point {
    public int x;
    public int y;
}

// true if the three points make a counter-clockwise turn
bool ccw (Point a, Point b, Point c) {
    return ((b.x - a.x) * (c.y - a.y)) > ((b.y - a.y) * (c.x - a.x));
}

int convex_hull (Point[] p, Point[] h) {
    int n = p.length;
    if (n == 0) return 0;
    // stable insertion sort by x only, as main_py.py's list.sort does
    for (int i = 1; i < n; i++) {
        Point key = p[i];
        int j = i - 1;
        while (j >= 0 && p[j].x > key.x) {
            p[j + 1] = p[j];
            j--;
        }
        p[j + 1] = key;
    }
    int size = 0;

    // lower hull
    for (int i = 0; i < n; i++) {
        while (size >= 2 && !ccw (h[size - 2], h[size - 1], p[i])) size--;
        h[size] = p[i];
        size++;
    }

    // upper hull
    int t = size + 1;
    for (int i = n - 2; i >= 0; i--) {
        while (size >= t && !ccw (h[size - 2], h[size - 1], p[i])) size--;
        h[size] = p[i];
        size++;
    }

    return size - 1;
}

void main () {
    int[] xs = { 16, 12, 0, -4, 16, 16, 16, 17, 5, 19, 3, 12, 3, 17, -3, -3, 0, -9, -4, 12 };
    int[] ys = { 3, 17, 6, -6, 6, -7, -3, -4, 19, -8, 16, 13, -4, 5, 15, -9, 11, -3, -2, 10 };
    Point[] points = new Point[20];
    for (int i = 0; i < 20; i++) {
        points[i] = Point () { x = xs[i], y = ys[i] };
    }
    Point[] hull = new Point[64];
    int count = convex_hull (points, hull);
    var sb = new StringBuilder ();
    sb.append ("Convex Hull: [");
    for (int i = 0; i < count; i++) {
        if (i > 0) sb.append (", ");
        sb.append ("(%d, %d)".printf (hull[i].x, hull[i].y));
    }
    sb.append ("]");
    print ("%s\n", sb.str);
}
