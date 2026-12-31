// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).

double nth_root (int precision, int n, double x) {
    double a = x / n;
    double threshold = 1 / Math.pow (10, precision);
    while (true) {
        // Newton's method: b = (1/n) * ((n-1)*a + x/(a**(n-1)))
        double b = (1.0 / n) * ((n - 1) * a + x / Math.pow (a, n - 1));
        if (Math.fabs (a - b) < threshold) {
            return b;
        }
        a = b;
    }
}

string root_name (int n) {
    switch (n) {
    case 1:
        return "identity";
    case 2:
        return "square root";
    case 3:
        return "cube root";
    default:
        return "%dth root".printf (n);
    }
}

void print_nth_root_table (string header, int[,] inputs) {
    print ("%s\n%s\n", header, string.nfill (50, '-'));
    for (int i = 0; i < inputs.length[0]; i++) {
        int precision = inputs[i, 0], n = inputs[i, 1], x = inputs[i, 2];
        string desc = "%s of %d at precision %d".printf (root_name (n), x, precision);
        print ("%-40s -> %.*f\n", desc, precision, nth_root (precision, n, x));
    }
}

void main () {
    print_nth_root_table ("Nth Root:", { { 10, 5, 34 }, { 20, 10, 42 }, { 30, 2, 5 } });
}
