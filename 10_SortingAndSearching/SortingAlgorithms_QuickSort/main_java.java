// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Adapted from the Rosetta Code Java solution (GFDL 1.3): class, imports and main added for the shared test data. See ATTRIBUTION.md.
import java.util.*;

public class Main {
    public static <E extends Comparable<? super E>> List<E> quickSort(List<E> arr) {
        if (arr.isEmpty())
            return arr;
        else {
            E pivot = arr.get(0);

            List<E> less = new LinkedList<E>();
            List<E> pivotList = new LinkedList<E>();
            List<E> more = new LinkedList<E>();

            // Partition
            for (E i: arr) {
                if (i.compareTo(pivot) < 0)
                    less.add(i);
                else if (i.compareTo(pivot) > 0)
                    more.add(i);
                else
                    pivotList.add(i);
            }

            // Recursively sort sublists
            less = quickSort(less);
            more = quickSort(more);

            // Concatenate results
            less.addAll(pivotList);
            less.addAll(more);
            return less;
        }
    }

    static String join(List<Integer> a) {
        StringBuilder sb = new StringBuilder();
        for (int x : a) sb.append(sb.length() > 0 ? " " : "").append(x);
        return sb.toString();
    }

    public static void main(String[] args) {
        List<Integer> a = Arrays.asList(4, 65, 2, -31, 0, 99, 2, 83, 782, 1);
        System.out.println(join(a));
        System.out.println(join(quickSort(a)));
    }
}
