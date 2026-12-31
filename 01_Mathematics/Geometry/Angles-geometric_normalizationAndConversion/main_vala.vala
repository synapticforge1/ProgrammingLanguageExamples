// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Transliterated from main_py.py (Rosetta Code has no Vala solution); no libm function is used because verify's valac line has no -lm (floor is an int64 cast). Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (has_target = false)]
delegate double Conv (double a);

double normalize (double angle, double n) {
    double a = angle;
    while (a <= -n) a += n;
    while (a >= n) a -= n;
    return a;
}

double normalize_deg (double a) { return normalize (a, 360); }
double normalize_grad (double a) { return normalize (a, 400); }
double normalize_mil (double a) { return normalize (a, 6400); }
double normalize_rad (double a) { return normalize (a, 2 * Math.PI); }
double deg_to_grad (double a) { return a * 10 / 9; }
double deg_to_mil (double a) { return a * 160 / 9; }
double deg_to_rad (double a) { return a * Math.PI / 180; }
double grad_to_deg (double a) { return a * 9 / 10; }
double grad_to_mil (double a) { return a * 16; }
double grad_to_rad (double a) { return a * Math.PI / 200; }
double mil_to_deg (double a) { return a * 9 / 160; }
double mil_to_grad (double a) { return a / 16; }
double mil_to_rad (double a) { return a * Math.PI / 3200; }
double rad_to_deg (double a) { return a * 180 / Math.PI; }
double rad_to_grad (double a) { return a * 200 / Math.PI; }
double rad_to_mil (double a) { return a * 3200 / Math.PI; }
double identity (double a) { return a; }

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
string fmt (double x) {
    double a = x < 0 ? -x : x;
    double p = a * 10000.0;
    double c = 134217729.0 * a;
    double ah = c - (c - a);
    double al = a - ah;
    double e = (ah * 10000.0 - p) + al * 10000.0;
    int64 n = (int64) p;
    double t = (p - (double) n) - 0.5;
    if (t > 0 || (t == 0 && e > 0)) {
        n++;
    } else if (t == 0 && e == 0 && n % 2 == 1) {
        n++;
    }
    string frac = "%04lld".printf (n % 10000);
    int len = 4;
    while (len > 1 && frac[len - 1] == '0') len--;
    return "%s%lld.%s".printf (x < 0 ? "-" : "", n / 10000, frac.substring (0, len));
}

string pad (string s) {
    var sb = new StringBuilder (s);
    while (sb.len < 16) sb.append_c (' ');
    return sb.str;
}

void main () {
    double[] angles = { -2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000 };
    string[] names = { "Degrees", "Gradians", "Mils", "Radians" };
    Conv[] normal = { normalize_deg, normalize_grad, normalize_mil, normalize_rad };
    Conv[,] convert = {
        { identity, deg_to_grad, deg_to_mil, deg_to_rad },
        { grad_to_deg, identity, grad_to_mil, grad_to_rad },
        { mil_to_deg, mil_to_grad, identity, mil_to_rad },
        { rad_to_deg, rad_to_grad, rad_to_mil, identity }
    };
    print ("%s\n", pad ("Angle") + pad ("Normalized") + pad ("Unit") + pad ("Degrees") + pad ("Gradians") + pad ("Mils") + "Radians");
    foreach (double angle in angles) {
        for (int i = 0; i < 4; i++) {
            double n = normal[i] (angle);
            print ("%s\n", pad (fmt (angle)) + pad (fmt (n)) + pad (names[i]) + pad (fmt (convert[i, 0] (n)))
                + pad (fmt (convert[i, 1] (n))) + pad (fmt (convert[i, 2] (n))) + fmt (convert[i, 3] (n)));
        }
    }
}
