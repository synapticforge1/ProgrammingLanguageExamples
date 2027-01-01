// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
// Note: `valac` builds without optimization unless told to; build a speed test with `-X -O2`.

delegate void Eliminate (double[] a, int n);

// The equations as n rows of n + 1 whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
double[] equations (int n) {
    var a = new double[n * (n + 1)];
    int64 seed = 1;
    int at = 0;
    for (int i = 0; i < n; i++) {
        int64 total = 0;
        for (int j = 0; j < n; j++) {
            seed = seed * 48271 % 2147483647;
            int64 number = seed % 2001 - 1000;
            a[at++] = (double) number;
            total += number * (j % 10 + 1);
        }
        a[at++] = (double) total;
    }
    return a;
}

// Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
void pivot (double[] a, int n, int k, int from) {
    int w = n + 1, best = k;
    for (int i = k + 1; i < n; i++)
        if (Math.fabs (a[i * w + k]) > Math.fabs (a[best * w + k])) best = i;
    if (best == k) return;
    for (int j = from; j < w; j++) {
        double t = a[k * w + j];
        a[k * w + j] = a[best * w + j];
        a[best * w + j] = t;
    }
}

// Finds the answers from the last one to the first.
double[] answers (double[] a, int n) {
    var x = new double[n];
    for (int i = n - 1; i >= 0; i--) {
        int row = i * (n + 1);
        double rest = a[row + n];
        for (int j = i + 1; j < n; j++) rest -= a[row + j] * x[j];
        x[i] = rest / a[row + i];
    }
    return x;
}

// Takes factor * the row that starts at `top` from the row that starts at `row`, for the columns from..to-1.
void subtract (double* row, double* top, double factor, int from, int to) {
    for (int j = from; j < to; j++) row[j] -= factor * top[j];
}

// Clears one column at a time.
void row_by_row (double[] a, int n) {
    int w = n + 1;
    double* p = a;
    for (int k = 0; k < n; k++) {
        pivot (a, n, k, k);
        for (int i = k + 1; i < n; i++) subtract (p + i * w, p + k * w, a[i * w + k] / a[k * w + k], k + 1, w);
    }
}

// Takes eight rows from one, each times its factor. The eight rows lie one after another, w numbers apart.
void subtract_eight (double* row, double* top, double* f, int w, int from) {
    double f0 = f[0], f1 = f[1], f2 = f[2], f3 = f[3], f4 = f[4], f5 = f[5], f6 = f[6], f7 = f[7];
    for (int j = from; j < w; j++) {
        row[j] = row[j] - f0 * top[j] - f1 * top[w + j] - f2 * top[2 * w + j] - f3 * top[3 * w + j]
            - f4 * top[4 * w + j] - f5 * top[5 * w + j] - f6 * top[6 * w + j] - f7 * top[7 * w + j];
    }
}

// Clears eight columns at a time.
void eight_columns (double[] a, int n) {
    int w = n + 1;
    double* p = a;
    for (int first = 0; first < n; first += 8) {
        int last = int.min (first + 8, n);
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for (int k = first; k < last; k++) {
            pivot (a, n, k, first);
            for (int i = k + 1; i < n; i++) {
                double factor = a[i * w + k] / a[k * w + k];
                a[i * w + k] = factor;
                subtract (p + i * w, p + k * w, factor, k + 1, last);
            }
        }
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for (int i = first + 1; i < last; i++)
            for (int k = first; k < i; k++) subtract (p + i * w, p + k * w, a[i * w + k], last, w);
        for (int i = last; i < n; i++) subtract_eight (p + i * w, p + first * w, p + i * w + first, w, last);
    }
}

void report (string name, int n, Eliminate eliminate) {
    double[] a = equations (n);
    var timer = new Timer ();
    eliminate (a, n);
    double[] x = answers (a, n);
    timer.stop ();
    double total = 0, worst = 0;
    for (int i = 0; i < n; i++) {
        total += x[i];
        worst = double.max (worst, Math.fabs (x[i] - (i % 10 + 1)));
    }
    print ("%s, %d equations: sum of the answers = %.6f, largest error %s 0.000000001\n", name, n, total,
        worst < 1e-9 ? "below" : "NOT below");
    stderr.printf ("%s, %d equations: %.3f ms\n", name, n, timer.elapsed () * 1000);
}

void main () {
    report ("Row by row", 500, row_by_row);
    report ("Fastest form", 500, eight_columns);
}
