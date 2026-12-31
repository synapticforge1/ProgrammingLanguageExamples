// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

struct Pt
{
    double x;
    double y;
}

// a point list with room for 32 vertices
struct Poly
{
    Pt[32] pts;
    int n;
}

fn void Poly.add(&self, Pt p)
{
    self.pts[self.n] = p;
    self.n++;
}

fn bool is_inside(Pt a, Pt b, Pt c)
{
    return (b.x - a.x) * (c.y - a.y) > (b.y - a.y) * (c.x - a.x);
}

fn Pt get_intersection(Pt a, Pt b, Pt p, Pt q)
{
    double a1 = b.y - a.y;
    double b1 = a.x - b.x;
    double c1 = a1 * a.x + b1 * a.y;
    double a2 = q.y - p.y;
    double b2 = p.x - q.x;
    double c2 = a2 * p.x + b2 * p.y;
    double d = a1 * b2 - a2 * b1;
    return { (b2 * c1 - b1 * c2) / d, (a1 * c2 - a2 * c1) / d };
}

fn Poly clip_polygon(Poly subject, Poly clipper)
{
    Poly result = subject;
    int len_clipper = clipper.n;
    for (int i = 0; i < len_clipper; i++)
    {
        Poly input_list = result;
        result.n = 0;
        int len_input = input_list.n;
        Pt a = clipper.pts[(i + len_clipper - 1) % len_clipper];
        Pt b = clipper.pts[i];
        for (int j = 0; j < len_input; j++)
        {
            Pt p = input_list.pts[(j + len_input - 1) % len_input];
            Pt q = input_list.pts[j];
            if (is_inside(a, b, q))
            {
                if (!is_inside(a, b, p))
                {
                    result.add(get_intersection(a, b, p, q));
                }
                result.add(q);
            }
            else if (is_inside(a, b, p))
            {
                result.add(get_intersection(a, b, p, q));
            }
        }
    }
    return result;
}

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
fn String fmt(double x)
{
    String s = string::tformat("%.14g", x);
    foreach (c : s)
    {
        if (c == '.' || c == 'e') return s;
    }
    return string::tformat("%s.0", s);
}

// hundredths as an integer, so every language writes the same text: 116.67
fn void? svg_path(File* f, Poly poly)
{
    for (int i = 0; i < poly.n; i++)
    {
        long x = (long)math::floor(poly.pts[i].x * 100 + 0.5);
        long y = (long)math::floor(poly.pts[i].y * 100 + 0.5);
        io::fprintf(f, "%s %d.%02d %d.%02d ", i == 0 ? "M" : "L", x / 100, x % 100, y / 100, y % 100)!;
    }
    io::fprint(f, "Z")!;
}

fn void? write_svg(String path, Poly subject, Poly clipper, Poly result)
{
    File f = file::open(path, "wb")!; // binary: keep LF line endings
    defer (void)f.close();
    io::fprint(&f, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n")!;
    io::fprint(&f, "<rect width=\"400\" height=\"400\" fill=\"white\"/>\n")!;
    io::fprint(&f, "<path d=\"")!;
    svg_path(&f, subject)!;
    io::fprint(&f, "\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n<path d=\"")!;
    svg_path(&f, clipper)!;
    io::fprint(&f, "\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n<path d=\"")!;
    svg_path(&f, result)!;
    io::fprint(&f, "\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n</svg>\n")!;
}

fn int main()
{
    Pt[9] sp = { {50, 150}, {200, 50}, {350, 150}, {350, 300}, {250, 300}, {200, 250}, {150, 350}, {100, 250}, {100, 200} };
    Pt[4] cp = { {100, 100}, {300, 100}, {300, 300}, {100, 300} };
    Poly subject;
    Poly clipper;
    foreach (p : sp) subject.add(p);
    foreach (p : cp) clipper.add(p);

    Poly result = clip_polygon(subject, clipper);

    io::printn("Clipped polygon:");
    for (int i = 0; i < result.n; i++)
    {
        io::printfn("(%s, %s)", fmt(result.pts[i].x), fmt(result.pts[i].y));
    }

    if (catch write_svg("plot.svg", subject, clipper, result)) return 1;
    io::printn("Wrote plot.svg");
    return 0;
}
