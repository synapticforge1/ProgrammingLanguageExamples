// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
import java.util.Arrays;

public class Main {
    static int jumpSearch(long[] a, long val) {
        int length = a.length;
        int jump = (int) Math.sqrt(length);
        int left = 0, right = 0;
        while (left < length && a[left] <= val) {
            right = Math.min(length - 1, left + jump);
            if (a[left] <= val && a[right] >= val) break;
            left += jump;
        }
        if (left >= length || a[left] > val) return -1;
        right = Math.min(length - 1, right);
        for (int i = left; i <= right && a[i] <= val; i++) {
            if (a[i] == val) return i;
        }
        return -1;
    }

    static void show(long[] a, long val) {
        int index = jumpSearch(a, val);
        System.out.println(index >= 0 ? val + ": index " + index : val + ": not in the list");
    }

    public static void main(String[] args) {
        long[] numbers = {1, 2, 3, 4, 5, 6, 7, 8, 9};
        System.out.println(Arrays.toString(numbers));
        for (long val : new long[] {5, 1, 9, 0, 10}) show(numbers, val);

        long[] primes = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
        System.out.println(Arrays.toString(primes));
        for (long val : new long[] {2, 3, 13, 29, 31, 1, 12, 40}) show(primes, val);
    }
}
