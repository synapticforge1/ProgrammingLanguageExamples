// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Transliterated from main_v.v (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// solve returns x with a * x = b (a square, non-singular), using
// Gaussian elimination with partial pivoting.
double[] solve (double[,] a, double[] b) {
    int n = b.length;
    double[,] m = a;
    double[] x = b;
    for (int col = 0; col < n; col++) {
        int piv = col;
        for (int r = col + 1; r < n; r++) {
            if (Math.fabs (m[r, col]) > Math.fabs (m[piv, col])) piv = r;
        }
        if (piv != col) {
            for (int c = 0; c < n; c++) {
                double t = m[col, c];
                m[col, c] = m[piv, c];
                m[piv, c] = t;
            }
            double t = x[col];
            x[col] = x[piv];
            x[piv] = t;
        }
        for (int r = col + 1; r < n; r++) {
            double factor = m[r, col] / m[col, col];
            for (int c = col; c < n; c++) m[r, c] -= factor * m[col, c];
            x[r] -= factor * x[col];
        }
    }
    double[] res = new double[n];
    for (int i = n - 1; i >= 0; i--) {
        double s = x[i];
        for (int c = i + 1; c < n; c++) s -= m[i, c] * res[c];
        res[i] = s / m[i, i];
    }
    return res;
}

// polyfit returns the coefficients (highest degree first) of the
// polynomial of that degree minimising the squared error on (xs, ys).
double[] polyfit (double[] xs, double[] ys, int degree) {
    int m = degree + 1;
    // Powers of x, computed once: xp[k, i] = xs[i]^k.
    double[,] xp = new double[2 * degree + 1, xs.length];
    for (int i = 0; i < xs.length; i++) xp[0, i] = 1.0;
    for (int k = 1; k <= 2 * degree; k++) {
        for (int i = 0; i < xs.length; i++) xp[k, i] = xp[k - 1, i] * xs[i];
    }
    // Normal equations: a[p, q] = sum_i x_i^(p+q), b[p] = sum_i y_i x_i^p.
    double[,] a = new double[m, m];
    double[] b = new double[m];
    for (int p = 0; p < m; p++) {
        for (int q = 0; q < m; q++) {
            double s = 0.0;
            for (int i = 0; i < xs.length; i++) s += xp[p + q, i];
            a[p, q] = s;
        }
        double s = 0.0;
        for (int i = 0; i < ys.length; i++) s += ys[i] * xp[p, i];
        b[p] = s;
    }
    double[] asc = solve (a, b); // ascending powers: b[0] + b[1] x + ...
    double[] desc = new double[m];
    for (int i = 0; i < m; i++) desc[i] = asc[m - 1 - i];
    return desc;
}

void main () {
    double[] xs = {0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0};
    double[] ys = {1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0};
    double[] c = polyfit (xs, ys, 2);
    print ("Coefficients (High to Low): [%.1f, %.1f, %.1f]\n", c[0], c[1], c[2]);
    print ("Equation: %.1fx^2 + %.1fx + %.1f\n", c[0], c[1], c[2]);
}
