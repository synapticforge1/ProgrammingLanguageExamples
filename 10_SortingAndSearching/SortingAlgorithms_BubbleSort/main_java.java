// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.stream.Collectors;

public class Main {
    public static <E extends Comparable<? super E>> void bubbleSort(E[] comparable) {
        boolean changed = false;
        do {
            changed = false;
            for (int a = 0; a < comparable.length - 1; a++) {
                if (comparable[a].compareTo(comparable[a + 1]) > 0) {
                    E tmp = comparable[a];
                    comparable[a] = comparable[a + 1];
                    comparable[a + 1] = tmp;
                    changed = true;
                }
            }
        } while (changed);
    }

    static String join(Integer[] a) {
        return Arrays.stream(a).map(String::valueOf).collect(Collectors.joining(" "));
    }

    public static void main(String[] args) {
        Integer[] a = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
        System.out.println(join(a));
        bubbleSort(a);
        System.out.println(join(a));
    }
}
