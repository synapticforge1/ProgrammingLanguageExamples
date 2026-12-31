// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
double dot (double[] a, double[] b) {
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
}

// the result is whole, so one decimal prints it like Python's repr ("5.0"); -0.0 is shown as 0.0
string fmt (double x) {
    return "%.1f".printf (x == 0 ? 0.0 : x);
}

void main () {
    // Define plane
    double[] plane_normal = { 0, 0, 1 };
    double[] plane_point = { 0, 0, 5 }; // Any point on the plane

    // Define ray
    double[] ray_direction = { 0, -1, -1 };
    double[] ray_point = { 0, 0, 10 }; // Any point along the ray

    double epsilon = 1e-6;
    double ndotu = dot (plane_normal, ray_direction);
    if (ndotu.abs () < epsilon) {
        print ("no intersection or line is within plane\n");
        return;
    }

    double[] w = new double[3];
    double[] psi = new double[3];
    for (int i = 0; i < 3; i++) w[i] = ray_point[i] - plane_point[i];
    double si = -dot (plane_normal, w) / ndotu;
    for (int i = 0; i < 3; i++) psi[i] = w[i] + si * ray_direction[i] + plane_point[i];

    print ("intersection at [%s, %s, %s]\n", fmt (psi[0]), fmt (psi[1]), fmt (psi[2]));
}
