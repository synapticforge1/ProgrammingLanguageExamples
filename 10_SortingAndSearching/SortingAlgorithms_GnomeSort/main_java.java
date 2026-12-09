// Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.stream.Collectors;

public class Main {
    public static void gnomeSort(int[] a)
    {
      int i=1;
      int j=2;

      while(i < a.length) {
        if ( a[i-1] <= a[i] ) {
          i = j; j++;
        } else {
          int tmp = a[i-1];
          a[i-1] = a[i];
          a[i--] = tmp;
          i = (i==0) ? j++ : i;
        }
      }
    }

    static String show(int[] a) {
        return Arrays.stream(a).mapToObj(String::valueOf).collect(Collectors.joining(" "));
    }

    public static void main(String[] args) {
        int[] a = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
        System.out.println(show(a));
        gnomeSort(a);
        System.out.println(show(a));
    }
}
