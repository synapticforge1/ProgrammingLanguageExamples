// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

fn double dot(double[3] a, double[3] b)
{
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
}

// the result is whole, so one decimal prints it like Python's repr ("5.0"); -0.0 is shown as 0.0
fn String fmt(double x)
{
    if (x == 0) x = 0.0;
    return string::tformat("%.1f", x);
}

fn void main()
{
    // Define plane
    double[3] plane_normal = { 0, 0, 1 };
    double[3] plane_point = { 0, 0, 5 }; // Any point on the plane

    // Define ray
    double[3] ray_direction = { 0, -1, -1 };
    double[3] ray_point = { 0, 0, 10 }; // Any point along the ray

    double epsilon = 1e-6;
    double ndotu = dot(plane_normal, ray_direction);
    if (math::abs(ndotu) < epsilon)
    {
        io::printn("no intersection or line is within plane");
        return;
    }

    double[3] w;
    for (int i = 0; i < 3; i++) w[i] = ray_point[i] - plane_point[i];
    double si = -dot(plane_normal, w) / ndotu;
    double[3] psi;
    for (int i = 0; i < 3; i++) psi[i] = w[i] + si * ray_direction[i] + plane_point[i];

    io::printfn("intersection at [%s, %s, %s]", fmt(psi[0]), fmt(psi[1]), fmt(psi[2]));
}
