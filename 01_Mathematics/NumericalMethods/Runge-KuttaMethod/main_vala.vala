// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Prints the lines of main_py.py; the "relative error" is the absolute one: y minus the exact solution.
delegate double Deriv (double x, double y);

void rk4 (Deriv f, double x0, double y0, double x1, int n, out double[] vx, out double[] vy) {
    vx = new double[n + 1];
    vy = new double[n + 1];
    double h = (x1 - x0) / n;
    double x = x0;
    double y = y0;
    vx[0] = x;
    vy[0] = y;

    for (int i = 1; i <= n; i++) {
        double k1 = h * f (x, y);
        double k2 = h * f (x + 0.5 * h, y + 0.5 * k1);
        double k3 = h * f (x + 0.5 * h, y + 0.5 * k2);
        double k4 = h * f (x + h, y + k3);
        x = x0 + i * h;
        y = y + (k1 + k2 + k2 + k3 + k3 + k4) / 6;
        vx[i] = x;
        vy[i] = y;
    }
}

double f (double x, double y) {
    return x * Math.sqrt (y);
}

void main () {
    double[] vx, vy;
    rk4 (f, 0, 1, 10, 100, out vx, out vy);

    for (int i = 0; i < vx.length; i += 10) {
        double x = vx[i];
        double y = vy[i];
        double relative_error = y - Math.pow (4 + x * x, 2) / 16;
        print ("y(%4.1f) =%10.5f (relative error:%+12.4e)\n", x, y, relative_error);
    }
}
