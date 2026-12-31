// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output format (the matrices and the "[%8.2f, ...]" rows of main_py.py). See ATTRIBUTION.md.
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.util.Locale;

public class Main {
    public static double[][] mult(double a[][], double b[][]){//a[m][n], b[n][p]
       if(a.length == 0) return new double[0][0];
       if(a[0].length != b.length) return null; //invalid dims

       int n = a[0].length;
       int m = a.length;
       int p = b[0].length;

       double ans[][] = new double[m][p];

       for(int i = 0;i < m;i++){
          for(int j = 0;j < p;j++){
             for(int k = 0;k < n;k++){
                ans[i][j] += a[i][k] * b[k][j];
             }
          }
       }
       return ans;
    }

    public static void main(String[] args) {
        PrintStream out = new PrintStream(System.out, false, StandardCharsets.UTF_8);
        double[][] m1 = {
            {-1.0,  1.0,  4.0},
            { 6.0, -4.0,  2.0},
            {-3.0,  5.0,  0.0},
            { 3.0,  7.0, -2.0}
        };
        double[][] m2 = {
            {-1.0,  1.0,  4.0,  8.0},
            { 6.0,  9.0, 10.0,  2.0},
            {11.0, -4.0,  5.0, -3.0}
        };
        for (double[] row : mult(m1, m2)) {
            StringBuilder sb = new StringBuilder("[");
            for (int j = 0; j < row.length; j++) {
                if (j > 0) sb.append(", ");
                sb.append(String.format(Locale.ROOT, "%8.2f", row[j]));
            }
            out.println(sb.append("]"));
        }
        out.flush();
    }
}
