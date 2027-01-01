// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
import java.util.Locale;
import java.util.function.DoubleBinaryOperator;
import java.util.function.IntToDoubleFunction;
import java.util.function.ObjIntConsumer;

public class Main {
    static final double END = 10;

    static double slope(double t, double y) {
        return t * Math.sqrt(y);
    }

    // The textbook form: works for any slope function and keeps every point.
    static double general(DoubleBinaryOperator f, int steps) {
        double h = END / steps;
        double[] ys = new double[steps + 1];
        ys[0] = 1;
        for (int i = 0; i < steps; i++) {
            double t = i * h, y = ys[i];
            double k1 = h * f.applyAsDouble(t, y);
            double k2 = h * f.applyAsDouble(t + h / 2, y + k1 / 2);
            double k3 = h * f.applyAsDouble(t + h / 2, y + k2 / 2);
            double k4 = h * f.applyAsDouble(t + h, y + k3);
            ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6;
        }
        return ys[steps];
    }

    // The same method with the slope written into the loop, and only the last point kept.
    static double writtenOut(double y, int steps) {
        double h = END / steps, half = h / 2, sixth = h / 6;
        for (int i = 0; i < steps; i++) {
            double t = i * h, mid = t + half;
            double a = t * Math.sqrt(y);
            double b = mid * Math.sqrt(y + half * a);
            double c = mid * Math.sqrt(y + half * b);
            double d = (t + h) * Math.sqrt(y + h * c);
            y += sixth * (a + 2 * (b + c) + d);
        }
        return y;
    }

    // Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
    static double extrapolation(DoubleBinaryOperator f, int steps) {
        double h = END / steps, y = 1;
        double[] table = new double[7];
        for (int i = 0; i < steps; i++) {
            double t = i * h, first = f.applyAsDouble(t, y);
            for (int k = 0; k < table.length; k++) {
                int parts = 2 * (k + 1);
                double part = h / parts;
                double before = y, now = y + part * first;
                for (int s = 1; s < parts; s++) {
                    double next = before + 2 * part * f.applyAsDouble(t + s * part, now);
                    before = now;
                    now = next;
                }
                table[k] = (before + now + part * f.applyAsDouble(t + h, now)) / 2;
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
    static void oneByOne(double[] ys, int steps) {
        for (int i = 0; i < ys.length; i++) ys[i] = writtenOut(ys[i], steps);
    }

    // Takes every start value one step further, then does the next step.
    static void sideBySide(double[] ys, int steps) {
        double h = END / steps;
        for (int step = 0; step < steps; step++) oneStep(ys, step * h, h);
    }

    // The values do not depend on each other, so the JVM turns this loop into vector instructions. It is a method of its own
    // because the JVM compiles a method that is called often better than a loop it is already running.
    static void oneStep(double[] ys, double t, double h) {
        double half = h / 2, sixth = h / 6, mid = t + half, end = t + h;
        for (int i = 0; i < ys.length; i++) {
            double y = ys[i];
            double a = t * Math.sqrt(y);
            double b = mid * Math.sqrt(y + half * a);
            double c = mid * Math.sqrt(y + half * b);
            double d = end * Math.sqrt(y + h * c);
            ys[i] = y + sixth * (a + 2 * (b + c) + d);
        }
    }

    static void reportOne(String name, int steps, IntToDoubleFunction solve) {
        long start = System.nanoTime();
        double y = solve.applyAsDouble(steps);
        double ms = (System.nanoTime() - start) / 1e6;
        // Neighbouring doubles near 676 are 2^-43 apart, so this is a whole number.
        int units = (int) ((y - 676) * 0x1p43);
        System.out.println(String.format(Locale.ROOT, "One start value, %s, %d steps: y(10) = %.6f, off by %d units in the last place",
                name, steps, y, units));
        System.err.println(String.format(Locale.ROOT, "One start value, %s, %d steps: %.3f ms", name, steps, ms));
    }

    static void reportMany(String name, int steps, ObjIntConsumer<double[]> solve) {
        double[] ys = new double[1000];
        for (int i = 0; i < ys.length; i++) ys[i] = 1 + i / 100.0;
        long start = System.nanoTime();
        solve.accept(ys, steps);
        double ms = (System.nanoTime() - start) / 1e6;
        double total = 0;
        for (double y : ys) total += y;
        System.out.println(String.format(Locale.ROOT, "%d start values, %s, %d steps: sum of y(10) = %.6f", ys.length, name, steps, total));
        System.err.println(String.format(Locale.ROOT, "%d start values, %s, %d steps: %.3f ms", ys.length, name, steps, ms));
    }

    public static void main(String[] args) {
        reportOne("general", 1_000_000, steps -> general(Main::slope, steps));
        reportOne("written out", 1_000_000, steps -> writtenOut(1, steps));
        reportOne("extrapolation", 10, steps -> extrapolation(Main::slope, steps));
        reportMany("one by one", 1000, Main::oneByOne);
        reportMany("side by side", 1000, Main::sideBySide);
    }
}
