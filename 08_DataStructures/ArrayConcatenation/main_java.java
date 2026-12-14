// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added. See ATTRIBUTION.md.
import java.util.Arrays;

public class Main {
    static int[] concat(int[] arrayA, int[] arrayB) {
        int[] array = new int[arrayA.length + arrayB.length];
        System.arraycopy(arrayA, 0, array, 0, arrayA.length);
        System.arraycopy(arrayB, 0, array, arrayA.length, arrayB.length);
        return array;
    }

    public static void main(String[] args) {
        int[] a = {1, 2, 3, 4, 5};
        int[] b = {6, 6, 6, 6, 6};
        System.out.println(Arrays.toString(a) + " ~ " + Arrays.toString(b) + " => " + Arrays.toString(concat(a, b)));
    }
}
