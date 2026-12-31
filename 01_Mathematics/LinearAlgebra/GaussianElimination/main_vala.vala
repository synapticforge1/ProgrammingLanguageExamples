// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out; |x| is written out because valac is not linked with -lm.
// Note (ARM): the C compiler may fuse a * b + c into one rounding step, which changes digits printed here;
// `valac -X -ffp-contract=off` turns that off. x64 builds do not fuse by default.

// each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros; ".0" on a whole number
string fmt (double x) {
    string s = "%.14g".printf (x);
    if (!s.contains (".") && !s.contains ("e")) {
        s += ".0";
    }
    return s;
}

double absd (double x) {
    return x < 0 ? -x : x;
}

// Lower Upper Decomposition (in place); false for a singular matrix
bool ludcmp (double[,] A, int[] idx, int n) {
    double[] vv = new double[n]; // Scaling information
    for (int i = 0; i < n; i++) {
        double max = 0;
        for (int j = 0; j < n; j++) {
            double temp = absd (A[i, j]);
            if (temp > max) max = temp;
        }
        if (max == 0) return false; // Singular Matrix!
        vv[i] = 1 / max; // Scaling
    }
    double tiny = 1e-20; // in case pivot element is zero
    for (int i = 0; ; i++) {
        for (int j = 0; j < i; j++) {
            double sum = A[j, i];
            for (int k = 0; k < j; k++) sum -= A[j, k] * A[k, i];
            A[j, i] = sum;
        }
        int jmax = 0;
        double max = 0;
        for (int j = i; j < n; j++) {
            double sum = A[j, i];
            for (int k = 0; k < i; k++) sum -= A[j, k] * A[k, i];
            A[j, i] = sum;
            double temp = vv[j] * absd (sum);
            if (temp >= max) {
                max = temp;
                jmax = j;
            }
        }
        if (i <= jmax) {
            for (int j = 0; j < n; j++) {
                double temp = A[jmax, j];
                A[jmax, j] = A[i, j];
                A[i, j] = temp;
            }
            vv[jmax] = vv[i];
        }
        idx[i] = jmax;
        if (i == n - 1) break;
        double t = A[i, i];
        if (t == 0) {
            t = tiny;
            A[i, i] = t;
        }
        t = 1 / t;
        for (int j = i + 1; j < n; j++) A[j, i] *= t;
    }
    return true;
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
void lubksb (double[,] A, int[] idx, double[] b, int n) {
    int ii = -1;
    for (int i = 0; i < n; i++) {
        int ix = idx[i];
        double sum = b[ix];
        b[ix] = b[i];
        if (ii > -1) {
            for (int j = ii; j < i; j++) sum -= A[i, j] * b[j];
        } else if (sum != 0) {
            ii = i;
        }
        b[i] = sum;
    }
    for (int i = n - 1; i >= 0; i--) {
        double sum = b[i];
        for (int j = i + 1; j < n; j++) sum -= A[i, j] * b[j];
        b[i] = sum / A[i, i];
    }
}

void main () {
    double[,] A = {
        {1.00, 0.00, 0.00, 0.00, 0.00, 0.00},
        {1.00, 0.63, 0.39, 0.25, 0.16, 0.10},
        {1.00, 1.26, 1.58, 1.98, 2.49, 3.13},
        {1.00, 1.88, 3.55, 6.70, 12.62, 23.80},
        {1.00, 2.51, 6.32, 15.88, 39.90, 100.28},
        {1.00, 3.14, 9.87, 31.01, 97.41, 306.02}
    };
    double[] b = {-0.01, 0.61, 0.91, 0.99, 0.60, 0.02};
    int n = 6;
    int[] idx = new int[n];
    if (!ludcmp (A, idx, n)) return;
    lubksb (A, idx, b, n);
    var sb = new StringBuilder ("[");
    for (int i = 0; i < n; i++) {
        if (i > 0) sb.append (", ");
        sb.append (fmt (b[i]));
    }
    sb.append ("]");
    print ("%s\n", sb.str);
}
