// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
import java.util.Locale;
import java.util.function.Consumer;

public class Main {
    // n rows of n + 1 numbers.
    static class Equations {
        final int n;
        final double[][] rows;

        // Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
        Equations(int n) {
            this.n = n;
            rows = new double[n][n + 1];
            long seed = 1;
            for (double[] row : rows) {
                long total = 0;
                for (int j = 0; j < n; j++) {
                    seed = seed * 48271 % 2147483647;
                    long number = seed % 2001 - 1000;
                    row[j] = number;
                    total += number * (j % 10 + 1);
                }
                row[n] = total;
            }
        }

        // Swaps the row with the largest number in column k with row k. This keeps rounding errors small.
        void pivot(int k) {
            int best = k;
            for (int i = k + 1; i < n; i++)
                if (Math.abs(rows[i][k]) > Math.abs(rows[best][k])) best = i;
            double[] row = rows[k];
            rows[k] = rows[best];
            rows[best] = row;
        }

        // Finds the answers from the last one to the first.
        double[] answers() {
            double[] x = new double[n];
            for (int i = n - 1; i >= 0; i--) {
                double rest = rows[i][n];
                for (int j = i + 1; j < n; j++) rest -= rows[i][j] * x[j];
                x[i] = rest / rows[i][i];
            }
            return x;
        }
    }

    // row -= factor * top, for the columns from..to-1. The JVM turns this loop into vector instructions.
    static void subtract(double[] row, double[] top, double factor, int from, int to) {
        for (int j = from; j < to; j++) row[j] -= factor * top[j];
    }

    // Clears one column at a time.
    static void rowByRow(Equations e) {
        for (int k = 0; k < e.n; k++) {
            e.pivot(k);
            double[] top = e.rows[k];
            for (int i = k + 1; i < e.n; i++) {
                double[] row = e.rows[i];
                subtract(row, top, row[k] / top[k], k + 1, e.n + 1);
            }
        }
    }

    // Takes four rows from one, each times its factor, which stands in the columns from `first` on. In a loop over eight rows at
    // once, the JVM did not use vector instructions as well, and took 1.5 times as long.
    static void subtractFour(double[] row, double[][] rows, int first, int from) {
        double[] t0 = rows[first], t1 = rows[first + 1], t2 = rows[first + 2], t3 = rows[first + 3];
        double f0 = row[first], f1 = row[first + 1], f2 = row[first + 2], f3 = row[first + 3];
        for (int j = from; j < row.length; j++) row[j] = row[j] - f0 * t0[j] - f1 * t1[j] - f2 * t2[j] - f3 * t3[j];
    }

    // Clears eight columns at a time.
    static void eightColumns(Equations e) {
        double[][] rows = e.rows;
        int n = e.n;
        for (int first = 0; first < n; first += 8) {
            int last = Math.min(first + 8, n);
            // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
            for (int k = first; k < last; k++) {
                e.pivot(k);
                double[] top = rows[k];
                for (int i = k + 1; i < n; i++) {
                    double[] row = rows[i];
                    double factor = row[k] / top[k];
                    row[k] = factor;
                    for (int j = k + 1; j < last; j++) row[j] -= factor * top[j];
                }
            }
            // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
            for (int i = first + 1; i < last; i++)
                for (int k = first; k < i; k++) subtract(rows[i], rows[k], rows[i][k], last, n + 1);
            for (int i = last; i < n; i++) {
                subtractFour(rows[i], rows, first, last);
                subtractFour(rows[i], rows, first + 4, last);
            }
        }
    }

    static void report(String name, int n, Consumer<Equations> eliminate) {
        Equations e = new Equations(n);
        long start = System.nanoTime();
        eliminate.accept(e);
        double[] x = e.answers();
        double ms = (System.nanoTime() - start) / 1e6;
        double total = 0, worst = 0;
        for (int i = 0; i < n; i++) {
            total += x[i];
            worst = Math.max(worst, Math.abs(x[i] - (i % 10 + 1)));
        }
        System.out.println(String.format(Locale.ROOT, "%s, %d equations: sum of the answers = %.6f, largest error %s 0.000000001",
                name, n, total, worst < 1e-9 ? "below" : "NOT below"));
        System.err.println(String.format(Locale.ROOT, "%s, %d equations: %.3f ms", name, n, ms));
    }

    public static void main(String[] args) {
        report("Row by row", 500, Main::rowByRow);
        report("Fastest form", 500, Main::eightColumns);
    }
}
