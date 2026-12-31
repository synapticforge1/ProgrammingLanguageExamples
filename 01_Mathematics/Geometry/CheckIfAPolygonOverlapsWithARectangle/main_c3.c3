// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Vector2
{
    double x;
    double y;
}

struct Projection
{
    double min;
    double max;
}

struct Rectangle
{
    double x;
    double y;
    double w;
    double h;
}

// A polygon is a slice of x, y pairs stored flat: x0, y0, x1, y1, ...
fn void get_axes(double[] poly, Vector2[] axes)
{
    int n = (int)(poly.len / 2);
    for (int i = 0; i < n; i++)
    {
        int j = (i + 1 == n) ? 0 : i + 1;
        double ex = poly[2 * i] - poly[2 * j];
        double ey = poly[2 * i + 1] - poly[2 * j + 1];
        axes[i] = { -ey, ex };
    }
}

fn Projection project_onto_axis(double[] poly, Vector2 axis)
{
    int n = (int)(poly.len / 2);
    double min_val = axis.x * poly[0] + axis.y * poly[1];
    double max_val = min_val;
    for (int i = 1; i < n; i++)
    {
        double p = axis.x * poly[2 * i] + axis.y * poly[2 * i + 1];
        if (p < min_val)
        {
            min_val = p;
        }
        else if (p > max_val)
        {
            max_val = p;
        }
    }
    return { min_val, max_val };
}

fn bool projections_overlap(Projection p1, Projection p2)
{
    return !(p1.max < p2.min || p2.max < p1.min);
}

fn void rect_to_polygon(Rectangle r, double[] poly)
{
    poly[0] = r.x;       poly[1] = r.y;
    poly[2] = r.x;       poly[3] = r.y + r.h;
    poly[4] = r.x + r.w; poly[5] = r.y + r.h;
    poly[6] = r.x + r.w; poly[7] = r.y;
}

fn bool polygon_overlaps_rect(double[] poly1, Rectangle rect)
{
    double[8] poly2;
    rect_to_polygon(rect, &poly2);
    Vector2[16] axes1;
    Vector2[4] axes2;
    int n1 = (int)(poly1.len / 2);
    get_axes(poly1, &axes1);
    get_axes(&poly2, &axes2);
    for (int i = 0; i < n1; i++)
    {
        if (!projections_overlap(project_onto_axis(poly1, axes1[i]), project_onto_axis(&poly2, axes1[i]))) return false;
    }
    for (int i = 0; i < 4; i++)
    {
        if (!projections_overlap(project_onto_axis(poly1, axes2[i]), project_onto_axis(&poly2, axes2[i]))) return false;
    }
    return true;
}

// all coordinates here are whole numbers, printed as integers
fn void print_poly(double[] poly)
{
    io::printf("{ ");
    for (int i = 0; i < (int)(poly.len / 2); i++)
    {
        if (i > 0) io::printf(", ");
        io::printf("{%d, %d}", (int)poly[2 * i], (int)poly[2 * i + 1]);
    }
    io::printf(" }");
}

fn String py_bool(bool b)
{
    return b ? "True" : "False";
}

fn void main()
{
    double[10] poly = { 0, 0, 0, 2, 1, 4, 2, 2, 2, 0 };
    Rectangle[2] rects = { { 4, 0, 2, 2 }, { 1, 0, 8, 2 } };
    double[8] pr;
    for (int k = 0; k < 2; k++)
    {
        rect_to_polygon(rects[k], &pr);
        io::printf("poly = ");
        print_poly(&poly);
        io::printf(",   rect%d = ", k + 1);
        print_poly(&pr);
        io::printfn("   =>   poly and rect%d overlap? %s", k + 1, py_bool(polygon_overlaps_rect(&poly, rects[k])));
    }
}
