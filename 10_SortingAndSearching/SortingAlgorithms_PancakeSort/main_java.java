// Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

public class Main {

	public static void main(String[] aArgs) {
		List<Integer> numbers = Arrays.asList( 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 );
		System.out.println(show(numbers));
		pancakeSort(numbers);
		System.out.println(show(numbers));
	}

	private static String show(List<Integer> aList) {
		return aList.stream().map(String::valueOf).collect(Collectors.joining(" "));
	}

	private static void pancakeSort(List<Integer> aList) {
		for ( int i = aList.size() - 1; i >= 0; i-- ) {
	    	int index = IntStream.rangeClosed(0, i).boxed().max(Comparator.comparing(aList::get)).get();

		    if ( index != i ) {
		    	flip(aList, index);
		    	flip(aList, i);
		    }
		}
	}

	private static void flip(List<Integer> aList, int aIndex) {
		if ( aIndex > 0 ) {
			Collections.reverse(aList.subList(0, aIndex + 1));
		}
	}

}
