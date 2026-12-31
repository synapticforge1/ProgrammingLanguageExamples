// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A complex number is a (real, imaginary) pair of doubles, as GLib has no complex type.
bool isint(double re, double im) {
    // from 2^52 up every double is a whole number; valac does not link -lm, so no floor()
    return im == 0 && (re - re) == 0 && (Math.fabs(re) >= 4503599627370496.0 || re == (double) (int64) re);
}

string py(bool b) {
    return b ? "True" : "False";
}

void main() {
    double[] re = { 1.0, 2, 3.0, 4.1, 3, 5.6 };
    double[] im = { 0, 0, 0.0, 0, 4, 0 };
    var sb = new StringBuilder("[");
    for (int i = 0; i < re.length; i++) {
        if (i > 0)
            sb.append(", ");
        sb.append(py(isint(re[i], im[i])));
    }
    sb.append("]");
    print("%s\n", sb.str);

    print("%s\n", py(isint(25.000000, 0)));
    print("%s\n", py(isint(24.999999, 0)));
    print("%s\n", py(isint(25.000100, 0)));
    print("%s\n", py(isint(-2.1e120, 0)));
    print("%s\n", py(isint(-5e-2, 0)));
    print("%s\n", py(isint(double.NAN, 0)));
    print("%s\n", py(isint(double.INFINITY, 0)));
    print("%s\n", py(isint(5.0, 0.0)));
    print("%s\n", py(isint(5, -5)));
}
