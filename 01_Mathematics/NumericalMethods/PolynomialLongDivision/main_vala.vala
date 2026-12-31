// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

int degree (ref double[] poly) {
    while (poly.length > 0 && poly[poly.length - 1] == 0) {
        poly.resize (poly.length - 1); // normalize
    }
    return poly.length - 1;
}

void poly_div (double[] n, double[] divisor, out double[] q, out double[] r) {
    double[] N = n;
    double[] D = divisor;
    int dD = degree (ref D);
    int dN = degree (ref N);
    if (dD < 0) error ("division by zero");
    if (dN >= dD) {
        q = new double[dN];
        while (dN >= dD) {
            double[] d = new double[dN - dD];
            foreach (double coeff in D) d += coeff;
            double mult = q[dN - dD] = N[N.length - 1] / d[d.length - 1];
            for (int i = 0; i < d.length; i++) d[i] *= mult;
            for (int i = 0; i < d.length; i++) N[i] -= d[i];
            dN = degree (ref N);
        }
    } else {
        q = { 0 };
    }
    r = N;
}

// the coefficients as a list; suffix follows a whole number ("" for the input, ".0" for the results)
string show (double[] poly, string suffix) {
    var sb = new StringBuilder ("[");
    for (int i = 0; i < poly.length; i++) {
        if (i > 0) sb.append (", ");
        sb.append ("%.14g".printf (poly[i]));
        if (poly[i] == Math.trunc (poly[i])) sb.append (suffix);
    }
    return sb.append ("]").str;
}

void main () {
    print ("POLYNOMIAL LONG DIVISION\n");
    double[] N = { -42, 0, -12, 1 };
    double[] D = { -3, 1, 0, 0 };
    print ("  %s / %s =\n", show (N, ""), show (D, ""));
    double[] q, r;
    poly_div (N, D, out q, out r);
    print (" %s remainder %s\n", show (q, ".0"), show (r, ".0"));
}
