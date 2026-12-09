// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.stream.Collectors;

public class Main {
    public static void cocktailSort( int[] A ){
    	boolean swapped;
    	do {
    		swapped = false;
    		for (int i =0; i<=  A.length  - 2;i++) {
    			if (A[ i ] > A[ i + 1 ]) {
    				//test whether the two elements are in the wrong order
    				int temp = A[i];
    				A[i] = A[i+1];
    				A[i+1]=temp;
    				swapped = true;
    			}
    		}
    		if (!swapped) {
    			//we can exit the outer loop here if no swaps occurred.
    			break;
    		}
    		swapped = false;
    		for (int i= A.length - 2;i>=0;i--) {
    			if (A[ i ] > A[ i + 1 ]) {
    				int temp = A[i];
    				A[i] = A[i+1];
    				A[i+1]=temp;
    				swapped = true;
    			}
    		}
    		//if no elements have been swapped, then the list is sorted
    	} while (swapped);
    }

    static void sortArray(int[] a) {
        cocktailSort(a);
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
