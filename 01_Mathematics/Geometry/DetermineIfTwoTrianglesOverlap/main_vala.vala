// Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
// Transliterated from main_py.py (Rosetta Code has no Vala solution), with the determinant written out as the 2D formula of the RC C solution (the same value as numpy's 3x3 one for these inputs). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A triangle is six numbers: x1, y1, x2, y2, x3, y3. The eight cases are those of main_py.py; each prints the result, then the expected result.

double det2D (double[] t) {
    return t[0] * (t[3] - t[5]) + t[2] * (t[5] - t[1]) + t[4] * (t[1] - t[3]);
}

// Triangles must be expressed anti-clockwise: swap the 2nd and 3rd points when allowed, else fail
bool check_tri_winding (double[] t, bool allow_reversed) {
    if (det2D (t) < 0.0) {
        if (!allow_reversed) {
            return false;
        }
        double x = t[2];
        double y = t[3];
        t[2] = t[4];
        t[3] = t[5];
        t[4] = x;
        t[5] = y;
    }
    return true;
}

// Points on the boundary are considered as colliding when on_boundary, else they are not
bool chk_edge (double[] t, double eps, bool on_boundary) {
    return on_boundary ? det2D (t) < eps : det2D (t) <= eps;
}

bool tri_tri_2d (double[] a1, double[] a2, double eps, bool allow_reversed, bool on_boundary) {
    double[] t1 = a1;
    double[] t2 = a2;
    if (!check_tri_winding (t1, allow_reversed) || !check_tri_winding (t2, allow_reversed)) {
        return false;
    }

    // For each edge E of one triangle, if all points of the other lie on the external side of E the triangles do not collide.
    for (int p = 0; p < 2; p++) {
        double[] a = (p == 0) ? t1 : t2;
        double[] b = (p == 0) ? t2 : t1;
        for (int i = 0; i < 3; i++) {
            int j = (i + 1) % 3;
            bool all = true;
            for (int k = 0; k < 3; k++) {
                double[] e = { a[2 * i], a[2 * i + 1], a[2 * j], a[2 * j + 1], b[2 * k], b[2 * k + 1] };
                if (!chk_edge (e, eps, on_boundary)) {
                    all = false;
                }
            }
            if (all) {
                return false;
            }
        }
    }
    return true;
}

string str (bool b) {
    return b ? "True" : "False";
}

void show (bool got, bool expected) {
    print ("%s %s\n", str (got), str (expected));
}

void main () {
    show (tri_tri_2d ({ 0, 0, 5, 0, 0, 5 }, { 0, 0, 5, 0, 0, 6 }, 0.0, false, true), true);
    show (tri_tri_2d ({ 0, 0, 0, 5, 5, 0 }, { 0, 0, 0, 6, 5, 0 }, 0.0, true, true), true);
    show (tri_tri_2d ({ 0, 0, 5, 0, 0, 5 }, { -10, 0, -5, 0, -1, 6 }, 0.0, false, true), false);
    show (tri_tri_2d ({ 0, 0, 5, 0, 2.5, 5 }, { 0, 4, 2.5, -1, 5, 4 }, 0.0, false, true), true);
    show (tri_tri_2d ({ 0, 0, 1, 1, 0, 2 }, { 2, 1, 3, 0, 3, 2 }, 0.0, false, true), false);
    show (tri_tri_2d ({ 0, 0, 1, 1, 0, 2 }, { 2, 1, 3, -2, 3, 4 }, 0.0, false, true), false);
    // Barely touching
    show (tri_tri_2d ({ 0, 0, 1, 0, 0, 1 }, { 1, 0, 2, 0, 1, 1 }, 0.0, false, true), true);
    show (tri_tri_2d ({ 0, 0, 1, 0, 0, 1 }, { 1, 0, 2, 0, 1, 1 }, 0.0, false, false), false);
}
