// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
import java.util.Arrays;

public class Main {
    static int fibonacciSearch(long[] lys, long val) {
        int fibMMinus2 = 0;
        int fibMMinus1 = 1;
        int fibM = fibMMinus1 + fibMMinus2;
        while (fibM < lys.length) {
            fibMMinus2 = fibMMinus1;
            fibMMinus1 = fibM;
            fibM = fibMMinus1 + fibMMinus2;
        }
        int index = -1;
        while (fibM > 1) {
            int i = Math.min(index + fibMMinus2, lys.length - 1);
            if (lys[i] < val) {
                fibM = fibMMinus1;
                fibMMinus1 = fibMMinus2;
                fibMMinus2 = fibM - fibMMinus1;
                index = i;
            } else if (lys[i] > val) {
                fibM = fibMMinus2;
                fibMMinus1 = fibMMinus1 - fibMMinus2;
                fibMMinus2 = fibM - fibMMinus1;
            } else {
                return i;
            }
        }
        if (fibMMinus1 != 0 && index < lys.length - 1 && lys[index + 1] == val) {
            return index + 1;
        }
        return -1;
    }

    static void show(long[] lys, long val) {
        int index = fibonacciSearch(lys, val);
        System.out.println(index >= 0 ? val + ": index " + index : val + ": not in the list");
    }

    public static void main(String[] args) {
        long[] numbers = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11};
        System.out.println(Arrays.toString(numbers));
        for (long val : new long[] {6, 1, 11, 0, 12}) {
            show(numbers, val);
        }

        long[] primes = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
        System.out.println(Arrays.toString(primes));
        for (long val : new long[] {2, 3, 13, 29, 31, 1, 12, 40}) {
            show(primes, val);
        }
    }
}
