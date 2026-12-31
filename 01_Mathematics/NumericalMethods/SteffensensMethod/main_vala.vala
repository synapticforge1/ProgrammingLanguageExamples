// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
delegate double Fun (double t);

double aitken (Fun f, double p0) {
    double p1 = f (p0);
    double p2 = f (p1);
    double p1m0 = p1 - p0;
    return p0 - p1m0 * p1m0 / (p2 - 2.0 * p1 + p0);
}

double steffensen_aitken (Fun f, double pinit, double tol, int maxiter) {
    double p0 = pinit;
    double p = aitken (f, p0);
    int iter = 1;
    while ((p - p0).abs () > tol && iter < maxiter) {
        p0 = p;
        p = aitken (f, p0);
        ++iter;
    }
    if ((p - p0).abs () > tol) return double.NAN;
    return p;
}

double de_casteljau (double c0, double c1, double c2, double t) {
    double s = 1.0 - t;
    double c01 = s * c0 + t * c1;
    double c12 = s * c1 + t * c2;
    return s * c01 + t * c12;
}

double x_convex_left_parabola (double t) {
    return de_casteljau (2.0, -8.0, 2.0, t);
}

double y_convex_right_parabola (double t) {
    return de_casteljau (1.0, 2.0, 3.0, t);
}

double implicit_equation (double x, double y) {
    return 5.0 * x * x + y - 5.0;
}

double f (double t) {
    double x = x_convex_left_parabola (t);
    double y = y_convex_right_parabola (t);
    return implicit_equation (x, y) + t;
}

void main () {
    double t0 = 0.0;
    for (int i = 0; i < 11; ++i) {
        print ("t0 = %.1f : ", t0);
        double t = steffensen_aitken (f, t0, 0.00000001, 1000);
        if (t.is_nan ()) {
            print ("no answer\n");
        } else {
            double x = x_convex_left_parabola (t);
            double y = y_convex_right_parabola (t);
            if (implicit_equation (x, y).abs () <= 0.000001) {
                print ("intersection at (%.10f, %.10f)\n", x, y);
            } else {
                print ("spurious solution\n");
            }
        }
        t0 += 0.1;
    }
}
