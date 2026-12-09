// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.stream.Collectors;

public class Main {
    public static <E extends Comparable<? super E>> void sort(E[] input) {
        int gap = input.length;
        boolean swapped = true;
        while (gap > 1 || swapped) {
            if (gap > 1) {
                gap = (int) (gap / 1.3);
            }
            swapped = false;
            for (int i = 0; i + gap < input.length; i++) {
                if (input[i].compareTo(input[i + gap]) > 0) {
                    E t = input[i];
                    input[i] = input[i + gap];
                    input[i + gap] = t;
                    swapped = true;
                }
            }
        }
    }

    static void sortArray(int[] a) {
        Integer[] boxed = Arrays.stream(a).boxed().toArray(Integer[]::new);
        sort(boxed);
        for (int i = 0; i < a.length; i++) a[i] = boxed[i];
    }

    static String show(int[] a) {
        return Arrays.stream(a).mapToObj(String::valueOf).collect(Collectors.joining(" "));
    }

    public static void main(String[] args) {
        int[] a = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
        System.out.println(show(a));
        sortArray(a);
        System.out.println(show(a));
    }
}
