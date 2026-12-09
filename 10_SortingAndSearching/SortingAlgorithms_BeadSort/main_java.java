// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated for a compile error in the original (undefined variable) and its random input. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.stream.Collectors;

public class Main {
    static int[] beadSort(int[] arr) {
        int max = arr[0];
        for (int i = 1; i < arr.length; i++)
            if (arr[i] > max)
                max = arr[i];

        //Set up abacus
        char[][] grid = new char[arr.length][max];
        int[] levelcount = new int[max];
        for (int i = 0; i < max; i++) {
            levelcount[i] = 0;
            for (int j = 0; j < arr.length; j++)
                grid[j][i] = '_';
        }

        //Drop the beads
        for (int i = 0; i < arr.length; i++) {
            int num = arr[i];
            for (int j = 0; num > 0; j++) {
                grid[levelcount[j]++][j] = '*';
                num--;
            }
        }
        //Count the beads
        int[] sorted = new int[arr.length];
        for (int i = 0; i < arr.length; i++) {
            int putt = 0;
            for (int j = 0; j < max && grid[arr.length - 1 - i][j] == '*'; j++)
                putt++;
            sorted[i] = putt;
        }

        return sorted;
    }

    static String show(int[] a) {
        return Arrays.stream(a).mapToObj(String::valueOf).collect(Collectors.joining(" "));
    }

    public static void main(String[] args) {
        int[] arr = {5, 3, 1, 7, 4, 1, 1, 20};
        System.out.println(show(arr));
        int[] sort = beadSort(arr);
        System.out.println(show(sort));
    }
}
