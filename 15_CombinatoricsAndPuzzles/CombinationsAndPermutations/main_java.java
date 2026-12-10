// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.math.BigInteger;

public class Main {
    public static void main(String[] args) {
        // Doubles are printed for the arguments to match the shared output (the Python version works in floats).
        for (int j = 1; j < 12; j++) {
            System.out.println("P(" + 12.0 + "," + (double) j + ") = " + permutation(12, j));
        }
        for (int k = 10; k < 60; k += 10) {
            System.out.println("C(" + 60.0 + "," + (double) k + ") = " + combination(60, k));
        }
    }

    public static BigInteger combination(int n, int k) {
        // Select value with smallest intermediate results
        //   combination(n, k) = combination(n, n-k)
        if (n - k < k) {
            k = n - k;
        }
        BigInteger result = permutation(n, k);
        while (k > 0) {
            result = result.divide(BigInteger.valueOf(k));
            k--;
        }
        return result;
    }

    public static BigInteger permutation(int n, int k) {
        BigInteger result = BigInteger.ONE;
        for (int i = n; i >= n - k + 1; i--) {
            result = result.multiply(BigInteger.valueOf(i));
        }
        return result;
    }
}
