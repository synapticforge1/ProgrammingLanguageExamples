// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
// Note: `valac` builds without optimization unless told to; build a speed test with `-X -O2`.

const double END = 10;

delegate double Slope (double t, double y);
delegate double SolveOne (int steps);
delegate void SolveMany (double[] ys, int steps);

double slope (double t, double y) {
    return t * Math.sqrt (y);
}

// The textbook form: works for any slope function and keeps every point.
double general (Slope f, int steps) {
    double h = END / steps;
    var ys = new double[steps + 1];
    ys[0] = 1;
    for (int i = 0; i < steps; i++) {
        double t = i * h, y = ys[i];
        double k1 = h * f (t, y);
        double k2 = h * f (t + h / 2, y + k1 / 2);
        double k3 = h * f (t + h / 2, y + k2 / 2);
        double k4 = h * f (t + h, y + k3);
        ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6;
    }
    return ys[steps];
}

// The same method with the slope written into the loop, and only the last point kept.
double written_out (double start, int steps) {
    double h = END / steps, half = h / 2, sixth = h / 6, y = start;
    for (int i = 0; i < steps; i++) {
        double t = i * h, mid = t + half;
        double a = t * Math.sqrt (y);
        double b = mid * Math.sqrt (y + half * a);
        double c = mid * Math.sqrt (y + half * b);
        double d = (t + h) * Math.sqrt (y + h * c);
        y += sixth * (a + 2 * (b + c) + d);
    }
    return y;
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
double extrapolation (Slope f, int steps) {
    double h = END / steps, y = 1;
    double table[7];
    for (int i = 0; i < steps; i++) {
        double t = i * h, first = f (t, y);
        for (int k = 0; k < 7; k++) {
            int parts = 2 * (k + 1);
            double part = h / parts;
            double before = y, now = y + part * first;
            for (int s = 1; s < parts; s++) {
                double next = before + 2 * part * f (t + s * part, now);
                before = now;
                now = next;
            }
            table[k] = (before + now + part * f (t + h, now)) / 2;
            for (int j = k - 1; j >= 0; j--) {
                double ratio = (double) parts / (2 * (j + 1));
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1);
            }
        }
        y = table[0];
    }
    return y;
}

// Finishes one start value before it begins the next.
void one_by_one (double[] ys, int steps) {
    for (int i = 0; i < ys.length; i++) ys[i] = written_out (ys[i], steps);
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so the C compiler
// turns the inner loop into vector instructions.
void side_by_side (double[] ys, int steps) {
    double h = END / steps, half = h / 2, sixth = h / 6;
    for (int step = 0; step < steps; step++) {
        double t = step * h, mid = t + half, end = t + h;
        for (int i = 0; i < ys.length; i++) {
            double y = ys[i];
            double a = t * Math.sqrt (y);
            double b = mid * Math.sqrt (y + half * a);
            double c = mid * Math.sqrt (y + half * b);
            double d = end * Math.sqrt (y + h * c);
            ys[i] = y + sixth * (a + 2 * (b + c) + d);
        }
    }
}

void report_one (string name, int steps, SolveOne solve) {
    var timer = new Timer ();
    double y = solve (steps);
    timer.stop ();
    // Neighbouring doubles near 676 are 2^-43 apart, so this is a whole number.
    int units = (int) ((y - 676) * (double) ((int64) 1 << 43));
    print ("One start value, %s, %d steps: y(10) = %.6f, off by %d units in the last place\n", name, steps, y, units);
    stderr.printf ("One start value, %s, %d steps: %.3f ms\n", name, steps, timer.elapsed () * 1000);
}

void report_many (string name, int steps, SolveMany solve) {
    var ys = new double[1000];
    for (int i = 0; i < ys.length; i++) ys[i] = 1 + i / 100.0;
    var timer = new Timer ();
    solve (ys, steps);
    timer.stop ();
    double total = 0;
    foreach (double y in ys) total += y;
    print ("%d start values, %s, %d steps: sum of y(10) = %.6f\n", ys.length, name, steps, total);
    stderr.printf ("%d start values, %s, %d steps: %.3f ms\n", ys.length, name, steps, timer.elapsed () * 1000);
}

void main () {
    report_one ("general", 1000000, steps => general (slope, steps));
    report_one ("written out", 1000000, steps => written_out (1, steps));
    report_one ("extrapolation", 10, steps => extrapolation (slope, steps));
    report_many ("one by one", 1000, one_by_one);
    report_many ("side by side", 1000, side_by_side);
}
