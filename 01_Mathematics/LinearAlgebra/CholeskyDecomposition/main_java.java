// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and the output format of main_py.py. See ATTRIBUTION.md.
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.util.Locale;

public class Main {
	public static double[][] chol(double[][] a){
		int m = a.length;
		double[][] l = new double[m][m]; //automatically initialzed to 0's
		for(int i = 0; i< m;i++){
			for(int k = 0; k < (i+1); k++){
				double sum = 0;
				for(int j = 0; j < k; j++){
					sum += l[i][j] * l[k][j];
				}
				l[i][k] = (i == k) ? Math.sqrt(a[i][i] - sum) :
					(1.0 / l[k][k] * (a[i][k] - sum));
			}
		}
		return l;
	}

	public static void show(PrintStream out, double[][] a) {
		for (double[] row : a) {
			StringBuilder sb = new StringBuilder();
			for (int c = 0; c < row.length; c++) {
				if (c > 0) sb.append(", ");
				sb.append(String.format(Locale.ROOT, "%9.5f", row[c]));
			}
			out.println(sb);
		}
	}

	public static void main(String[] args){
		PrintStream out = new PrintStream(System.out, false, StandardCharsets.UTF_8);
		double[][] test1 = {{25, 15, -5},
							{15, 18, 0},
							{-5, 0, 11}};
		double[][] test2 = {{18, 22, 54, 42},
							{22, 70, 86, 62},
							{54, 86, 174, 134},
							{42, 62, 134, 106}};
		out.println("Test 1: ");
		show(out, test1);
		out.println();
		out.println("Lower Cholesky 1: ");
		show(out, chol(test1));
		out.println();
		out.println("Test 2: ");
		show(out, test2);
		out.println();
		out.println("Lower Cholesky 2: ");
		show(out, chol(test2));
		out.flush();
	}
}
