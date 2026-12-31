// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Point {
    public double x;
    public double y;
}

Point point (double x, double y) {
    Point p = Point ();
    p.x = x;
    p.y = y;
    return p;
}

bool is_inside (Point a, Point b, Point c) {
    return (b.x - a.x) * (c.y - a.y) > (b.y - a.y) * (c.x - a.x);
}

Point get_intersection (Point a, Point b, Point p, Point q) {
    double a1 = b.y - a.y;
    double b1 = a.x - b.x;
    double c1 = a1 * a.x + b1 * a.y;
    double a2 = q.y - p.y;
    double b2 = p.x - q.x;
    double c2 = a2 * p.x + b2 * p.y;
    double d = a1 * b2 - a2 * b1;
    return point ((b2 * c1 - b1 * c2) / d, (a1 * c2 - a2 * c1) / d);
}

Point[] clip_polygon (Point[] subject, Point[] clipper) {
    Point[] result = {};
    foreach (Point p in subject) {
        result += p;
    }
    int len_clipper = clipper.length;
    for (int i = 0; i < len_clipper; i++) {
        Point[] input_list = result;
        result = {};
        int len_input = input_list.length;
        Point a = clipper[(i + len_clipper - 1) % len_clipper];
        Point b = clipper[i];
        for (int j = 0; j < len_input; j++) {
            Point p = input_list[(j + len_input - 1) % len_input];
            Point q = input_list[j];
            if (is_inside (a, b, q)) {
                if (!is_inside (a, b, p)) {
                    result += get_intersection (a, b, p, q);
                }
                result += q;
            } else if (is_inside (a, b, p)) {
                result += get_intersection (a, b, p, q);
            }
        }
    }
    return result;
}

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
string fmt (double x) {
    string s = "%.14g".printf (x);
    if (!s.contains (".") && !s.contains ("e")) {
        s += ".0";
    }
    return s;
}

// hundredths as an integer, so every language writes the same text: 116.67 (the values are positive, so the cast
// truncates like floor, which would need -lm)
string svg_path (Point[] pts) {
    var sb = new StringBuilder ();
    for (int i = 0; i < pts.length; i++) {
        int64 x = (int64) (pts[i].x * 100 + 0.5);
        int64 y = (int64) (pts[i].y * 100 + 0.5);
        sb.append_printf ("%s %" + int64.FORMAT + ".%02" + int64.FORMAT + " %" + int64.FORMAT + ".%02" + int64.FORMAT + " ",
                          i == 0 ? "M" : "L", x / 100, x % 100, y / 100, y % 100);
    }
    sb.append ("Z");
    return sb.str;
}

void main () {
    Point[] subject = { point (50, 150), point (200, 50), point (350, 150), point (350, 300), point (250, 300), point (200, 250), point (150, 350), point (100, 250), point (100, 200) };
    Point[] clipper = { point (100, 100), point (300, 100), point (300, 300), point (100, 300) };
    Point[] result = clip_polygon (subject, clipper);

    print ("Clipped polygon:\n");
    foreach (Point p in result) {
        print ("(%s, %s)\n", fmt (p.x), fmt (p.y));
    }

    var sb = new StringBuilder ();
    sb.append ("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n");
    sb.append ("<rect width=\"400\" height=\"400\" fill=\"white\"/>\n");
    sb.append ("<path d=\"" + svg_path (subject) + "\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n");
    sb.append ("<path d=\"" + svg_path (clipper) + "\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n");
    sb.append ("<path d=\"" + svg_path (result) + "\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n");
    sb.append ("</svg>\n");
    try {
        FileUtils.set_contents ("plot.svg", sb.str);
    } catch (FileError e) {
        stderr.printf ("%s\n", e.message);
    }
    print ("Wrote plot.svg\n");
}
