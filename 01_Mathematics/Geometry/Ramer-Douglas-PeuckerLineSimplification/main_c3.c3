// Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

const int COUNT = 10;
double[COUNT] xs = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 };
double[COUNT] ys = { 0, 0.1, -0.1, 5, 6, 7, 8.1, 9, 9, 9 };

// Whole numbers print without ".0", like main_py.py's json.dumps; %g prints -0.1 as -0.1.
fn String fmt(double v)
{
    return string::tformat("%g", v);
}

fn double perpendicular_distance(int p, int a, int b)
{
    double dx = xs[b] - xs[a];
    double dy = ys[b] - ys[a];
    double mag = math::sqrt(dx * dx + dy * dy);
    if (mag > 0) return math::abs((ys[p] - ys[a]) * dx - (xs[p] - xs[a]) * dy) / mag;
    return 0.0;
}

// Appends the indices of the points kept between start and end to out; returns the new length.
fn int simplify_dp(int start, int end, double tolerance, int[] out, int n)
{
    double max_distance = 0.0;
    int index = 0;
    for (int i = start + 1; i < end; i++)
    {
        double d = perpendicular_distance(i, start, end);
        if (d > max_distance)
        {
            max_distance = d;
            index = i;
        }
    }
    if (max_distance > tolerance)
    {
        n = simplify_dp(start, index, tolerance, out, n);
        n--; // drop the duplicate middle point
        return simplify_dp(index, end, tolerance, out, n);
    }
    out[n] = start;
    out[n + 1] = end;
    return n + 2;
}

fn void main()
{
    int[COUNT] kept;
    int n = simplify_dp(0, COUNT - 1, 1.0, &kept, 0);
    io::print("LineString [");
    for (int k = 0; k < n; k++)
    {
        if (k > 0) io::print(", ");
        io::printf("[%s, %s]", fmt(xs[kept[k]]), fmt(ys[kept[k]]));
    }
    io::printn("]");
}
