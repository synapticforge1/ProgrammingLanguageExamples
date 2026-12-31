// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (the Rosetta Code Java solution needs the Jama library, which verify does not install, so this uses the one-sided Jacobi method of the Rosetta Code V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74).
import java.io.PrintStream;
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.util.Arrays;

public class Main {
    static PrintStream out;

    // 14 significant digits, an exact tie going to the even digit; Double.toString is the shortest form
    static String fmt(double x) {
        return Double.toString(new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN)).doubleValue());
    }

    static String rowText(double[] r) {
        StringBuilder sb = new StringBuilder("[");
        for (int j = 0; j < r.length; j++) {
            if (j > 0) sb.append(", ");
            sb.append(fmt(r[j]));
        }
        return sb.append("]").toString();
    }

    // returns {u (m x n), sigma (1 x n), vt (n x n)} with a = u * diag(sigma) * vt
    static double[][][] svd(double[][] a) {
        int m = a.length, n = a[0].length;
        double[][] w = new double[m][];
        for (int i = 0; i < m; i++) w[i] = a[i].clone();
        double[][] v = new double[n][n];
        for (int i = 0; i < n; i++) v[i][i] = 1.0;
        for (int sweep = 0; sweep < 100; sweep++) {
            double off = 0.0;
            for (int p = 0; p < n - 1; p++) {
                for (int q = p + 1; q < n; q++) {
                    double alpha = 0.0, beta = 0.0, gamma = 0.0;
                    for (int i = 0; i < m; i++) {
                        alpha += w[i][p] * w[i][p];
                        beta += w[i][q] * w[i][q];
                        gamma += w[i][p] * w[i][q];
                    }
                    off = Math.max(off, Math.abs(gamma));
                    if (alpha == 0.0 || beta == 0.0 || Math.abs(gamma) <= 1e-14 * Math.sqrt(alpha * beta)) continue;
                    double zeta = (beta - alpha) / (2.0 * gamma);
                    double t = Math.copySign(1.0 / (Math.abs(zeta) + Math.sqrt(1.0 + zeta * zeta)), zeta);
                    double c = 1.0 / Math.sqrt(1.0 + t * t);
                    double s = c * t;
                    for (int i = 0; i < m; i++) {
                        double wp = w[i][p], wq = w[i][q];
                        w[i][p] = c * wp - s * wq;
                        w[i][q] = s * wp + c * wq;
                    }
                    for (int i = 0; i < n; i++) {
                        double vp = v[i][p], vq = v[i][q];
                        v[i][p] = c * vp - s * vq;
                        v[i][q] = s * vp + c * vq;
                    }
                }
            }
            if (off < 1e-13) break;
        }
        double[] sg = new double[n];
        double[][] uu = new double[m][n];
        for (int j = 0; j < n; j++) {
            double norm = 0.0;
            for (int i = 0; i < m; i++) norm += w[i][j] * w[i][j];
            sg[j] = Math.sqrt(norm);
            if (sg[j] > 0.0)
                for (int i = 0; i < m; i++) uu[i][j] = w[i][j] / sg[j];
        }
        Integer[] order = new Integer[n];
        for (int i = 0; i < n; i++) order[i] = i;
        Arrays.sort(order, (x, y) -> Double.compare(sg[y], sg[x]));   // stable
        double[][] u = new double[m][n];
        double[][] vt = new double[n][n];
        double[][] sigma = new double[1][n];
        for (int nj = 0; nj < n; nj++) {
            int oj = order[nj];
            sigma[0][nj] = sg[oj];
            for (int i = 0; i < m; i++) u[i][nj] = uu[i][oj];
            for (int i = 0; i < n; i++) vt[nj][i] = v[i][oj];
        }
        for (int j = 0; j < n; j++) {
            double first = 0.0;
            for (int i = 0; i < m; i++)
                if (Math.abs(u[i][j]) > 1e-9) { first = u[i][j]; break; }
            if (first < 0.0) {
                for (int i = 0; i < m; i++) u[i][j] = -u[i][j];
                for (int i = 0; i < n; i++) vt[j][i] = -vt[j][i];
            }
        }
        return new double[][][] {u, sigma, vt};
    }

    public static void main(String[] args) {
        out = new PrintStream(System.out, false, java.nio.charset.StandardCharsets.UTF_8);
        double[][][] data = {
            {{3, 0}, {4, 5}},
            {{1, 2}, {4, 5}, {5, 3}},
        };
        for (int idx = 0; idx < data.length; idx++) {
            double[][] a = data[idx];
            int m = a.length, n = a[0].length;
            double[][][] r = svd(a);
            double[][] u = r[0], vt = r[2];
            double[] sigma = r[1][0];
            if (idx > 0) out.println();
            out.println("A (" + m + " x " + n + "):");
            for (double[] row : a) out.println(rowText(row));
            out.println("\nU Factor:");
            for (double[] row : u) out.println(rowText(row));
            out.println("\nSingular Values:");
            out.println(rowText(sigma));
            out.println("\nVT Factor:");
            for (double[] row : vt) out.println(rowText(row));
            double err = 0.0;
            for (int i = 0; i < m; i++)
                for (int j = 0; j < n; j++) {
                    double sum = 0.0;
                    for (int k = 0; k < n; k++) sum += u[i][k] * sigma[k] * vt[k][j];
                    err = Math.max(err, Math.abs(sum - a[i][j]));
                }
            out.println("\nU * Sigma * VT reproduces A: " + (err < 1e-12 ? "yes" : "no"));
        }
        out.flush();
    }
}
