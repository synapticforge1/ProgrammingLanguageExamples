// Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
// Transliterated from main_py.py (Rosetta Code has no Vala solution); sqrt is loaded from libm.so.6 by dlopen because valac does not link libm by itself. Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? name, int flags);

[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* lib, string name);

[CCode (has_target = false)]
delegate double LibmFn (double x);

LibmFn c_sqrt;

// Whole numbers print without ".0", like main_py.py's json.dumps; %g prints -0.1 as -0.1.
string fmt (double v) {
    return "%g".printf (v);
}

double perpendicular_distance (double[] point, double[] start, double[] end) {
    double dx = end[0] - start[0];
    double dy = end[1] - start[1];
    double mag = c_sqrt (dx * dx + dy * dy);
    if (mag > 0) {
        return ((point[1] - start[1]) * dx - (point[0] - start[0]) * dy).abs () / mag;
    }
    return 0.0;
}

// Returns the indices of the points kept between start and end.
int[] simplify_dp (double[,] coords, int start, int end, double tolerance) {
    double max_distance = 0.0;
    int index = 0;
    for (int i = start + 1; i < end; i++) {
        double[] p = { coords[i, 0], coords[i, 1] };
        double[] a = { coords[start, 0], coords[start, 1] };
        double[] b = { coords[end, 0], coords[end, 1] };
        double d = perpendicular_distance (p, a, b);
        if (d > max_distance) {
            max_distance = d;
            index = i;
        }
    }
    if (max_distance > tolerance) {
        int[] r1 = simplify_dp (coords, start, index, tolerance);
        int[] r2 = simplify_dp (coords, index, end, tolerance);
        // combine, removing the duplicate middle point
        int[] result = {};
        for (int k = 0; k < r1.length - 1; k++) {
            result += r1[k];
        }
        foreach (int v in r2) {
            result += v;
        }
        return result;
    }
    int[] pair = { start, end };
    return pair;
}

void main () {
    void* m = dlopen ("libm.so.6", 2) ?? dlopen (null, 2); // Note (Mac): it has no libm.so.6, but its libm is always loaded and null finds it
    c_sqrt = (LibmFn) dlsym (m, "sqrt");
    double[,] coords = {
        { 0, 0 }, { 1, 0.1 }, { 2, -0.1 }, { 3, 5 }, { 4, 6 },
        { 5, 7 }, { 6, 8.1 }, { 7, 9 }, { 8, 9 }, { 9, 9 }
    };
    int[] kept = simplify_dp (coords, 0, coords.length[0] - 1, 1.0);
    var sb = new StringBuilder ("LineString [");
    for (int n = 0; n < kept.length; n++) {
        if (n > 0) {
            sb.append (", ");
        }
        sb.append ("[" + fmt (coords[kept[n], 0]) + ", " + fmt (coords[kept[n], 1]) + "]");
    }
    sb.append ("]");
    print ("%s\n", sb.str);
}
