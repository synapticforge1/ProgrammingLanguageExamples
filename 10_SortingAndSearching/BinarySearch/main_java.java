// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {

    // iterative version (RC BinarySearchIterative)
    public static int binarySearch(int[] nums, int check) {
        int hi = nums.length - 1;
        int lo = 0;
        while (hi >= lo) {
            int guess = (lo + hi) >>> 1;  // from OpenJDK
            if (nums[guess] > check) {
                hi = guess - 1;
            } else if (nums[guess] < check) {
                lo = guess + 1;
            } else {
                return guess;
            }
        }
        return -1;
    }

    // recursive version (RC BinarySearchRecursive)
    public static int binarySearch(int[] haystack, int needle, int lo, int hi) {
        if (hi < lo) {
            return -1;
        }
        int guess = (hi + lo) / 2;
        if (haystack[guess] > needle) {
            return binarySearch(haystack, needle, lo, guess - 1);
        } else if (haystack[guess] < needle) {
            return binarySearch(haystack, needle, guess + 1, hi);
        }
        return guess;
    }

    static void report(int needle, int index) {
        if (index == -1) {
            System.out.println(needle + " is not found.");
        } else {
            System.out.println(needle + " is at index " + index + ".");
        }
    }

    public static void main(String[] args) {
        int[] haystack = {-31, 0, 1, 2, 2, 4, 65, 83, 99, 782};
        report(2, binarySearch(haystack, 2));
        report(782, binarySearch(haystack, 782));
        report(5, binarySearch(haystack, 5, 0, haystack.length - 1));
        report(-31, binarySearch(haystack, -31, 0, haystack.length - 1));
    }
}
