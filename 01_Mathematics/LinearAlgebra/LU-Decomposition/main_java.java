// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py: fixed decimals, right-aligned, rows in brackets). See ATTRIBUTION.md.
import static java.util.Arrays.stream;
import java.util.Locale;
import static java.util.stream.IntStream.range;

public class Main {

    static double dotProduct(double[] a, double[] b) {
        return range(0, a.length).mapToDouble(i -> a[i] * b[i]).sum();
    }

    static double[][] matrixMul(double[][] A, double[][] B) {
        double[][] result = new double[A.length][B[0].length];
        double[] aux = new double[B.length];

        for (int j = 0; j < B[0].length; j++) {

            for (int k = 0; k < B.length; k++)
                aux[k] = B[k][j];

            for (int i = 0; i < A.length; i++)
                result[i][j] = dotProduct(A[i], aux);
        }
        return result;
    }

    static double[][] pivotize(double[][] m) {
        int n = m.length;
        double[][] id = range(0, n).mapToObj(j -> range(0, n)
                .mapToDouble(i -> i == j ? 1 : 0).toArray())
                .toArray(double[][]::new);

        for (int i = 0; i < n; i++) {
            double maxm = m[i][i];
            int row = i;
            for (int j = i; j < n; j++)
                if (m[j][i] > maxm) {
                    maxm = m[j][i];
                    row = j;
                }

            if (i != row) {
                double[] tmp = id[i];
                id[i] = id[row];
                id[row] = tmp;
            }
        }
        return id;
    }

    static double[][][] lu(double[][] A) {
        int n = A.length;
        double[][] L = new double[n][n];
        double[][] U = new double[n][n];
        double[][] P = pivotize(A);
        double[][] A2 = matrixMul(P, A);

        for (int j = 0; j < n; j++) {
            L[j][j] = 1;
            for (int i = 0; i < j + 1; i++) {
                double s1 = 0;
                for (int k = 0; k < i; k++)
                    s1 += U[k][j] * L[i][k];
                U[i][j] = A2[i][j] - s1;
            }
            for (int i = j; i < n; i++) {
                double s2 = 0;
                for (int k = 0; k < j; k++)
                    s2 += U[k][j] * L[i][k];
                L[i][j] = (A2[i][j] - s2) / U[j][j];
            }
        }
        return new double[][][]{L, U, P};
    }

    // the title, then each row as "[ a  b  c ]" with every value formatted by fmt (a printf pattern)
    static void print(String title, double[][] m, String fmt) {
        System.out.println("\n" + title);
        for (double[] row : m) {
            StringBuilder sb = new StringBuilder("[ ");
            for (int j = 0; j < row.length; j++) {
                if (j > 0) sb.append("  ");
                sb.append(String.format(Locale.US, fmt, row[j]));
            }
            System.out.println(sb.append(" ]"));
        }
    }

    public static void main(String[] args) {
        double[][] a = {{1.0, 3, 5}, {2.0, 4, 7}, {1.0, 1, 0}};

        double[][] b = {{11.0, 9, 24, 2}, {1.0, 5, 2, 6}, {3.0, 17, 18, 1},
        {2.0, 5, 7, 1}};

        double[][][] r = lu(a);
        System.out.println("EXAMPLE 1:-");
        print("A:", a, "%1.0f");
        print("L:", r[0], "%7.5f");
        print("U:", r[1], "%8.5f");
        print("P:", r[2], "%1.0f");

        r = lu(b);
        System.out.println("\nEXAMPLE 2:-");
        print("A:", b, "%2.0f");
        print("L:", r[0], "%7.5f");
        print("U:", r[1], "%8.5f");
        print("P:", r[2], "%1.0f");
    }
}
