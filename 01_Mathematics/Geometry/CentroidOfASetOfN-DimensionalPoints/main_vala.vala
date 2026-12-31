// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
double[] centroid(double[,] pts, int n, int d) {
    var ctr = new double[d];
    for (int j = 0; j < d; j++) {
        ctr[j] = 0.0;
        for (int i = 0; i < n; i++) {
            ctr[j] += pts[i, j];
        }
        ctr[j] /= n;
    }
    return ctr;
}

// the fewest decimals that read back as the same double (double.to_string () prints 17 digits); ".0" on a whole number, like Python's repr
string fmt(double x) {
    string s = "";
    for (int p = 0; p <= 17; p++) {
        s = ("%." + p.to_string() + "f").printf(x);
        if (double.parse(s) == x) break;
    }
    return s.contains(".") ? s : s + ".0";
}

void show(double[,] pts, int n, int d) {
    var sb = new StringBuilder();
    sb.append("{");
    for (int i = 0; i < n; i++) {
        if (i > 0) sb.append(", ");
        sb.append("{");
        for (int j = 0; j < d; j++) {
            if (j > 0) sb.append(", ");
            sb.append(fmt(pts[i, j]));
        }
        sb.append("}");
    }
    sb.append("} => Centroid: {");
    double[] ctr = centroid(pts, n, d);
    for (int j = 0; j < d; j++) {
        if (j > 0) sb.append(", ");
        sb.append(fmt(ctr[j]));
    }
    sb.append("}");
    print("%s\n", sb.str);
}

void main() {
    show({ {1.0}, {2.0}, {3.0} }, 3, 1);
    show({ {8.0, 2.0}, {0.0, 0.0} }, 2, 2);
    show({ {5.0, 5.0, 0.0}, {10.0, 10.0, 0.0} }, 2, 3);
    show({ {1.0, 3.1, 6.5}, {-2.0, -5.0, 3.4}, {-7.0, -4.0, 9.0}, {2.0, 0.0, 3.0} }, 4, 3);
    show({ {0.0, 0.0, 0.0, 0.0, 1.0}, {0.0, 0.0, 0.0, 1.0, 0.0}, {0.0, 0.0, 1.0, 0.0, 0.0}, {0.0, 1.0, 0.0, 0.0, 0.0} }, 4, 5);
}
