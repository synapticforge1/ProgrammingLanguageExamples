// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (the Rosetta Code Java solution uses a different elimination, whose last digits differ, so every language follows main_py.py). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;

public class Main {

    public static void main(String[] args) {
        double[][] A = {
            {1.00, 0.00, 0.00, 0.00, 0.00, 0.00},
            {1.00, 0.63, 0.39, 0.25, 0.16, 0.10},
            {1.00, 1.26, 1.58, 1.98, 2.49, 3.13},
            {1.00, 1.88, 3.55, 6.70, 12.62, 23.80},
            {1.00, 2.51, 6.32, 15.88, 39.90, 100.28},
            {1.00, 3.14, 9.87, 31.01, 97.41, 306.02}
        };
        double[] b = {-0.01, 0.61, 0.91, 0.99, 0.60, 0.02};
        int[] idx = ludcmp(A);
        if (idx == null) return;
        lubksb(A, idx, b);
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < b.length; i++) {
            if (i > 0) sb.append(", ");
            sb.append(fmt(b[i]));
        }
        System.out.println(sb.append("]"));
    }

    // 14 significant digits, an exact tie going to the even digit (D74); Double.toString is the shortest form
    static String fmt(double x) {
        return Double.toString(new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN)).doubleValue());
    }

    // Lower Upper Decomposition (in place); null for a singular matrix
    static int[] ludcmp(double[][] A) {
        int n = A.length;
        int[] idx = new int[n]; // Output vector with row permutations from partial pivoting
        double[] vv = new double[n]; // Scaling information
        for (int i = 0; i < n; i++) {
            double max = 0;
            for (int j = 0; j < n; j++) {
                double temp = Math.abs(A[i][j]);
                if (temp > max) max = temp;
            }
            if (max == 0) return null; // Singular Matrix!
            vv[i] = 1 / max; // Scaling
        }
        double tiny = 1e-20; // in case pivot element is zero
        for (int i = 0; ; i++) {
            for (int j = 0; j < i; j++) {
                double sum = A[j][i];
                for (int k = 0; k < j; k++) sum -= A[j][k] * A[k][i];
                A[j][i] = sum;
            }
            int jmax = 0;
            double max = 0;
            for (int j = i; j < n; j++) {
                double sum = A[j][i];
                for (int k = 0; k < i; k++) sum -= A[j][k] * A[k][i];
                A[j][i] = sum;
                double temp = vv[j] * Math.abs(sum);
                if (temp >= max) {
                    max = temp;
                    jmax = j;
                }
            }
            if (i <= jmax) {
                for (int j = 0; j < n; j++) {
                    double temp = A[jmax][j];
                    A[jmax][j] = A[i][j];
                    A[i][j] = temp;
                }
                vv[jmax] = vv[i];
            }
            idx[i] = jmax;
            if (i == n - 1) break;
            double temp = A[i][i];
            if (temp == 0) A[i][i] = temp = tiny;
            temp = 1 / temp;
            for (int j = i + 1; j < n; j++) A[j][i] *= temp;
        }
        return idx;
    }

    // Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
    static void lubksb(double[][] A, int[] idx, double[] b) {
        int n = idx.length;
        int ii = -1;
        for (int i = 0; i < n; i++) {
            int ix = idx[i];
            double sum = b[ix];
            b[ix] = b[i];
            if (ii > -1) {
                for (int j = ii; j < i; j++) sum -= A[i][j] * b[j];
            } else if (sum != 0) {
                ii = i;
            }
            b[i] = sum;
        }
        for (int i = n - 1; i >= 0; i--) {
            double sum = b[i];
            for (int j = i + 1; j < n; j++) sum -= A[i][j] * b[j];
            b[i] = sum / A[i][i];
        }
    }
}
