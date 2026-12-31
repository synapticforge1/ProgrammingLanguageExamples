// Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
[CCode (has_target = false)]
delegate double Func1 (double x);

double test_func (double x) {
    return Math.cos (x);
}

double mapper (double x, double min_x, double max_x, double min_to, double max_to) {
    return (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to;
}

double[] cheb_coef (Func1 func, int n, double min, double max) {
    double[] coef = new double[n];
    for (int i = 0; i < n; i++) {
        // Nodes are calculated on the interval [-1, 1] then mapped to [min, max]
        double node = Math.cos (Math.PI * (i + 0.5) / n);
        double f = func (mapper (node, -1, 1, min, max)) * 2 / n;
        for (int j = 0; j < n; j++) {
            coef[j] += f * Math.cos (Math.PI * j * (i + 0.5) / n);
        }
    }
    return coef;
}

double cheb_approx (double x, int n, double min, double max, double[] coef) {
    double x_mapped = mapper (x, min, max, -1, 1);
    if (n == 0) return 0;
    if (n == 1) return coef[0] / 2;

    double p0 = 1.0;       // T_0(x)
    double p1 = x_mapped;  // T_1(x)
    double res = coef[0] / 2 + coef[1] * p1;

    double two_x = 2 * x_mapped;
    for (int i = 2; i < n; i++) {
        double p2 = two_x * p1 - p0;
        res += coef[i] * p2;
        p0 = p1;
        p1 = p2;
    }
    return res;
}

void main () {
    int n = 10;
    double min = 0, max = 1;
    double[] c = cheb_coef (test_func, n, min, max);

    print ("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12\n");
    for (int i = 0; i <= 20; i++) {
        double x = mapper (i, 0.0, 20.0, min, max);
        double f = test_func (x);
        double approx = cheb_approx (x, n, min, max, c);
        print ("\t%.3f \t%.10f \t%.10f \t%s\n", x, f, approx, (approx - f).abs () < 1e-12 ? "yes" : "no");
    }
}
