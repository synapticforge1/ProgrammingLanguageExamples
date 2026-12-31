// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
import java.math.BigDecimal;
import java.math.RoundingMode;

public class Main {

    public static double nthroot(int n, double A, double p) {
        if (A < 0) {
            System.err.println("A < 0"); // we handle only real positive numbers
            return -1;
        } else if (A == 0) {
            return 0;
        }
        double x_prev = A;
        double x = A / n; // starting "guessed" value...
        while (Math.abs(x - x_prev) > p) {
            x_prev = x;
            x = ((n - 1.0) * x + A / Math.pow(x, n - 1.0)) / n;
        }
        return x;
    }

    static String rootName(int n) {
        return switch (n) {
            case 1 -> "identity";
            case 2 -> "square root";
            case 3 -> "cube root";
            default -> n + "th root";
        };
    }

    public static void main(String[] args) {
        int[][] inputs = {{10, 5, 34}, {20, 10, 42}, {30, 2, 5}}; // precision, n, x
        System.out.println("Nth Root:");
        System.out.println("-".repeat(50));
        for (int[] t : inputs) {
            int precision = t[0], n = t[1], x = t[2];
            String desc = rootName(n) + " of " + x + " at precision " + precision;
            double result = nthroot(n, x, 1 / Math.pow(10, precision));
            // Note (Java): String.format("%.30f") fills up with zeros after the shortest form of a double, so BigDecimal prints the exact value.
            System.out.printf("%-40s -> %s%n", desc,
                new BigDecimal(result).setScale(precision, RoundingMode.HALF_EVEN).toPlainString());
        }
    }
}
