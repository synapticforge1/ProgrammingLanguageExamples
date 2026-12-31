// Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

struct Point
{
    int x;
    int y;
}

// true if the three points make a counter-clockwise turn
fn bool ccw(Point a, Point b, Point c)
{
    return ((b.x - a.x) * (c.y - a.y)) > ((b.y - a.y) * (c.x - a.x));
}

fn int convex_hull(Point[] p, Point[] h)
{
    int n = (int)p.len;
    if (n == 0) return 0;
    // stable insertion sort by x only, as main_py.py's list.sort does
    for (int i = 1; i < n; i++)
    {
        Point key = p[i];
        int j = i - 1;
        while (j >= 0 && p[j].x > key.x)
        {
            p[j + 1] = p[j];
            j--;
        }
        p[j + 1] = key;
    }
    int size = 0;

    // lower hull
    for (int i = 0; i < n; i++)
    {
        while (size >= 2 && !ccw(h[size - 2], h[size - 1], p[i])) size--;
        h[size] = p[i];
        size++;
    }

    // upper hull
    int t = size + 1;
    for (int i = n - 2; i >= 0; i--)
    {
        while (size >= t && !ccw(h[size - 2], h[size - 1], p[i])) size--;
        h[size] = p[i];
        size++;
    }

    return size - 1;
}

fn void main()
{
    Point[20] points = {
        { 16, 3 }, { 12, 17 }, { 0, 6 }, { -4, -6 }, { 16, 6 },
        { 16, -7 }, { 16, -3 }, { 17, -4 }, { 5, 19 }, { 19, -8 },
        { 3, 16 }, { 12, 13 }, { 3, -4 }, { 17, 5 }, { -3, 15 },
        { -3, -9 }, { 0, 11 }, { -9, -3 }, { -4, -2 }, { 12, 10 }
    };
    Point[64] hull;
    int count = convex_hull(&points, &hull);
    io::print("Convex Hull: [");
    for (int i = 0; i < count; i++)
    {
        if (i > 0) io::print(", ");
        io::printf("(%d, %d)", hull[i].x, hull[i].y);
    }
    io::printn("]");
}
