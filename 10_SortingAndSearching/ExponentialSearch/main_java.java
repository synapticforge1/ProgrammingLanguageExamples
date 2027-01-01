// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
import java.util.Arrays;

public class Main {
    static int binarySearch(long[] lys, long val) {
        int first = 0;
        int last = lys.length - 1;
        int index = -1;
        while (first <= last && index == -1) {
            int mid = (first + last) / 2;
            if (lys[mid] == val) {
                index = mid;
            } else if (val < lys[mid]) {
                last = mid - 1;
            } else {
                first = mid + 1;
            }
        }
        return index;
    }

    static int exponentialSearch(long[] lys, long val) {
        if (lys[0] == val) {
            return 0;
        }
        int index = 1;
        while (index < lys.length && lys[index] <= val) {
            index *= 2;
        }
        return binarySearch(Arrays.copyOf(lys, Math.min(index, lys.length)), val);
    }

    static void show(long[] lys, long val) {
        int index = exponentialSearch(lys, val);
        System.out.println(index >= 0 ? val + ": index " + index : val + ": not in the list");
    }

    public static void main(String[] args) {
        long[] numbers = {1, 2, 3, 4, 5, 6, 7, 8};
        System.out.println(Arrays.toString(numbers));
        for (long val : new long[] {3, 1, 8, 0, 9}) {
            show(numbers, val);
        }

        long[] primes = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
        System.out.println(Arrays.toString(primes));
        for (long val : new long[] {2, 3, 13, 29, 31, 1, 12, 40}) {
            show(primes, val);
        }
    }
}
