// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

delegate double Func (double x);

// lcoef[n, i]: coefficient of x^i in the Legendre polynomial of degree n
double[,] lege_coef (int N) {
    var lcoef = new double[N + 1, N + 1];
    lcoef[0, 0] = lcoef[1, 1] = 1;
    for (int n = 2; n <= N; n++) {
        lcoef[n, 0] = -(n - 1) * lcoef[n - 2, 0] / n;
        for (int i = 1; i <= n; i++) {
            lcoef[n, i] = ((2 * n - 1) * lcoef[n - 1, i - 1] - (n - 1) * lcoef[n - 2, i]) / n;
        }
    }
    return lcoef;
}

double lege_eval (double[,] lcoef, int n, double x) {
    double s = lcoef[n, n];
    for (int i = n; i > 0; i--) {
        s = s * x + lcoef[n, i - 1];
    }
    return s;
}

double lege_diff (double[,] lcoef, int n, double x) {
    return n * (x * lege_eval (lcoef, n, x) - lege_eval (lcoef, n - 1, x)) / (x * x - 1);
}

void lege_roots (int N, out double[] lroots, out double[] weight) {
    var lcoef = lege_coef (N);
    lroots = new double[N];
    weight = new double[N];
    for (int i = 1; i <= N; i++) {
        double x = Math.cos (Math.PI * (i - 0.25) / (N + 0.5));
        double x1 = 0; // Note (Vala 0.56): without a value here valac rejects the do-while test, although the loop body sets x1 first.
        // Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
        do {
            x1 = x;
            x -= lege_eval (lcoef, N, x) / lege_diff (lcoef, N, x);
        } while (Math.fabs (x - x1) > 1e-14);
        lroots[i - 1] = x;

        x1 = lege_diff (lcoef, N, x);
        weight[i - 1] = 2 / ((1 - x * x) * x1 * x1);
    }
}

double lege_inte (Func f, double a, double b, int N) {
    double[] lroots, weight;
    lege_roots (N, out lroots, out weight);
    double c1 = (b - a) / 2, c2 = (b + a) / 2, sum = 0;
    for (int i = 0; i < N; i++) {
        sum += weight[i] * f (c1 * lroots[i] + c2);
    }
    return c1 * sum;
}

void main () {
    for (int n = 3; n <= 9; n++) {
        print ("%d   %.10g\n", n, lege_inte (x => Math.exp (x), -3, 3, n));
    }
}
