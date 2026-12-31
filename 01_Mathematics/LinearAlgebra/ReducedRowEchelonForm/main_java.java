// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Transliterated from main_py.py (the Rosetta Code Java solution needs Apache Commons Math fractions, which a single-file launch cannot load). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.PrintStream;
import java.util.Locale;

public class Main {
    static void toReducedRowEchelonForm(double[][] M) {
        if (M.length == 0) return;
        int lead = 0;
        int rowCount = M.length;
        int columnCount = M[0].length;
        for (int r = 0; r < rowCount; r++) {
            if (lead >= columnCount) {
                return;
            }
            int i = r;
            while (M[i][lead] == 0) {
                i++;
                if (i == rowCount) {
                    i = r;
                    lead++;
                    if (columnCount == lead) {
                        return;
                    }
                }
            }
            double[] t = M[i];
            M[i] = M[r];
            M[r] = t;
            double lv = M[r][lead];
            for (int j = 0; j < columnCount; j++) M[r][j] = M[r][j] / lv;
            for (i = 0; i < rowCount; i++) {
                if (i != r) {
                    lv = M[i][lead];
                    for (int j = 0; j < columnCount; j++) M[i][j] = M[i][j] - lv * M[r][j];
                }
            }
            lead++;
        }
    }

    public static void main(String[] args) {
        PrintStream out = new PrintStream(System.out, false, java.nio.charset.StandardCharsets.UTF_8);
        double[][] mtx = {
            { 1, 2, -1, -4},
            { 2, 3, -1, -11},
            {-2, 0, -3, 22},
        };
        toReducedRowEchelonForm(mtx);
        for (double[] rw : mtx) {
            StringBuilder sb = new StringBuilder("[");
            for (int j = 0; j < rw.length; j++) {
                if (j > 0) sb.append(", ");
                sb.append(String.format(Locale.ROOT, "%.1f", rw[j]));
            }
            out.println(sb.append("]"));
        }
        out.flush();
    }
}
