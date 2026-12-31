// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output (adds the parenthesization listing of main_py.py). See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class Main {

    public static void main(String[] args) {
        for (String u : aux(4, 0)) {
            System.out.println(u);
        }
        System.out.println();
        runMatrixChainMultiplication(new int[] {5, 6, 3, 1});
        runMatrixChainMultiplication(new int[] {1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2});
        runMatrixChainMultiplication(new int[] {1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10});
    }

    // All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
    private static List<String> aux(int n, int k) {
        List<String> r = new ArrayList<>();
        if (n == 1) {
            r.add(String.valueOf(k));
        } else if (n == 2) {
            r.add("[" + k + ", " + (k + 1) + "]");
        } else {
            for (int i = 1; i < n; i++) {
                for (String u : aux(i, k)) {
                    for (String v : aux(n - i, k + i)) {
                        r.add("[" + u + ", " + v + "]");
                    }
                }
            }
        }
        return r;
    }

    private static void runMatrixChainMultiplication(int[] dims) {
        System.out.printf("Dims  : %s%n", Arrays.toString(dims));
        int total = matrixChainOrder(dims);
        System.out.printf("Order : %s%n", getOptimalParenthesizations());
        System.out.printf("Cost  : %d%n%n", total);
    }

    private static int[][]cost;
    private static int[][]order;

    public static int matrixChainOrder(int[] dims) {
        int n = dims.length - 1;
        cost = new int[n][n];
        order = new int[n][n];

        for (int lenMinusOne = 1 ; lenMinusOne < n ; lenMinusOne++) {
            for (int i = 0; i < n - lenMinusOne; i++) {
                int j = i + lenMinusOne;
                cost[i][j] = Integer.MAX_VALUE;
                for (int k = i; k < j; k++) {
                    int currentCost = cost[i][k] + cost[k+1][j] + dims[i]*dims[k+1]*dims[j+1];
                    if (currentCost < cost[i][j]) {
                        cost[i][j] = currentCost;
                        order[i][j] = k;
                    }
                }
            }
        }
        return cost[0][n-1];
    }

    private static String getOptimalParenthesizations() {
        return getOptimalParenthesizations(order, 0, order.length - 1);
    }

    private static String getOptimalParenthesizations(int[][]s, int i, int j) {
        if (i == j) {
            return String.format("%c", i+65);
        }
        else {
            StringBuilder sb = new StringBuilder();
            sb.append("(");
            sb.append(getOptimalParenthesizations(s, i, s[i][j]));
            sb.append(getOptimalParenthesizations(s, s[i][j] + 1, j));
            sb.append(")");
            return sb.toString();
        }
    }

}
