// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.
import java.util.Arrays;

public class Main {
    static int interpolationSearch(long[] a, long val) {
        int low = 0, high = a.length - 1;
        while (low <= high && val >= a[low] && val <= a[high]) {
            if (a[low] == a[high]) return low; // val lies between two equal numbers, so it is that number
            int index = low + (int) ((double) (high - low) / (a[high] - a[low]) * (val - a[low]));
            if (a[index] == val) return index;
            if (a[index] < val) low = index + 1;
            else high = index - 1;
        }
        return -1;
    }

    static void show(long[] a, long val) {
        int index = interpolationSearch(a, val);
        System.out.println(index >= 0 ? val + ": index " + index : val + ": not in the list");
    }

    public static void main(String[] args) {
        long[] numbers = {1, 2, 3, 4, 5, 6, 7, 8};
        System.out.println(Arrays.toString(numbers));
        for (long val : new long[] {6, 1, 8, 0, 9}) show(numbers, val);

        long[] primes = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
        System.out.println(Arrays.toString(primes));
        for (long val : new long[] {2, 3, 13, 29, 31, 1, 12, 40}) show(primes, val);

        long[] single = {4};
        System.out.println(Arrays.toString(single));
        show(single, 4);
    }
}
