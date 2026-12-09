// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.stream.Collectors;

public class Main {
    public static void countingSort(int[] array, int min, int max){
       int[] count= new int[max - min + 1];
       for(int number : array){
          count[number - min]++;
       }
       int z= 0;
       for(int i= min;i <= max;i++){
          while(count[i - min] > 0){
             array[z]= i;
             z++;
             count[i - min]--;
          }
       }
    }

    static void sortArray(int[] a) {
        countingSort(a, Arrays.stream(a).min().getAsInt(), Arrays.stream(a).max().getAsInt());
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
