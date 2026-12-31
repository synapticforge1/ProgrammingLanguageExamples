// Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
delegate double Interpolator (double xin);

Interpolator thiele_interpolator (double[] x, double[] y) {
    int n = y.length;
    double[,] rho = new double[n, n];
    for (int i = 0; i < n; i++) {
        rho[i, 0] = y[i];
    }
    for (int i = 0; i < n - 1; i++) {
        rho[i, 1] = (x[i] - x[i + 1]) / (rho[i, 0] - rho[i + 1, 0]);
    }
    for (int i = 2; i < n; i++) {
        for (int j = 0; j < n - i; j++) {
            rho[j, i] = (x[j] - x[j + i]) / (rho[j, i - 1] - rho[j + 1, i - 1]) + rho[j + 1, i - 2];
        }
    }

    // the closure keeps its own copies of the table
    double[] xs = x, ys = y;
    return (xin) => {
        double a = 0.0;
        for (int i = n - 1; i > 1; i--) {
            a = (xin - xs[i - 1]) / (rho[0, i] - rho[0, i - 2] + a);
        }
        return ys[0] + (xin - xs[0]) / (rho[0, 1] + a);
    };
}

void main () {
    // task 1: build 32 row trig table
    double[] x_val = new double[32], t_sin = new double[32], t_cos = new double[32], t_tan = new double[32];
    for (int i = 0; i < 32; i++) {
        x_val[i] = i * 0.05;
        t_sin[i] = Math.sin (x_val[i]);
        t_cos[i] = Math.cos (x_val[i]);
        t_tan[i] = Math.tan (x_val[i]);
    }

    // task 2: define inverses
    var i_sin = thiele_interpolator (t_sin, x_val);
    var i_cos = thiele_interpolator (t_cos, x_val);
    var i_tan = thiele_interpolator (t_tan, x_val);

    // task 3: demonstrate identities
    print ("%.10f\n", 6 * i_sin (0.5));
    print ("%.10f\n", 3 * i_cos (0.5));
    print ("%.10f\n", 4 * i_tan (1.0));
}
